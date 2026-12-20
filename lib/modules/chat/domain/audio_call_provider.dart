import 'dart:async';
import 'dart:math' show Random;

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';

import 'states/agora_state.dart';

// Provider
final agoraProvider = StateNotifierProvider<AgoraNotifier, AgoraState>((ref) {
  return AgoraNotifier(ref);
});

class AgoraNotifier extends StateNotifier<AgoraState> {
  AgoraNotifier(this.ref) : super(AgoraState());

  final Ref ref;
  RtcEngine? _rtcEngine;
  RtcEngineEventHandler? _rtcEngineEventHandler;
  Timer? _timer;
  Timer? _waitForReceiverTimer; // Timer for waiting for receiver to join
  final ChannelProfileType _channelProfileType =
      ChannelProfileType.channelProfileLiveBroadcasting;

  RtcEngine? get agoraEngine => _rtcEngine;

  // Add these properties to your AgoraNotifier class
  AudioPlayer? _ringingPlayer;
  bool _isRinging = false;

  // Update meeting info
  void updateCallInfo(CallInfo meetingInfo) {
    state = state.copyWith(callInfo: meetingInfo);
  }

  // Play ringing sound when waiting for receiver
  void startRingingSound() {
    _ringingPlayer ??= AudioPlayer();

    if (!_isRinging) {
      _isRinging = true;

      // Load the sound file
      _ringingPlayer!
          .setAudioSource(AudioSource.asset('assets/sound/calling_sound.mp3'));

      // Set volume (0.0 to 1.0)
      _ringingPlayer!.setVolume(0.8);

      // Loop the ringing sound
      _ringingPlayer!.setLoopMode(LoopMode.all);

      // Play the ringing sound
      _ringingPlayer!.play();

      log.d('Ringing sound started, Agora ringing');
    }
  }

// Stop ringing sound
  void stopRingingSound() {
    if (_isRinging && _ringingPlayer != null) {
      _ringingPlayer!.pause();
      _ringingPlayer!.stop();
      _isRinging = false;

      log.d('Ringing sound stopped, Agora ringing');
    }
  }

// Release resources
  void disposeRingingSound() {
    stopRingingSound();
    _ringingPlayer?.dispose();
    _ringingPlayer = null;
  }

  // Initialize call
  Future<void> initializeCall() async {
    await requestPermissions();

    state = state.copyWith(remoteUid: "", callState: CallState.calling);

    _rtcEngine = createAgoraRtcEngine();
    await _rtcEngine?.initialize(RtcEngineContext(
      appId: state.callInfo?.appId ?? "",
      channelProfile: ChannelProfileType.channelProfileCommunication,
    ));

    _rtcEngineEventHandler = RtcEngineEventHandler(
        onError: (ErrorCodeType err, String msg) {
      log.d('[onError] err: $err, msg: $msg, Agora error message');
      ToastNotification.showSimpleNotification(
        title: err.name == "errTokenExpired" ? "Session expired." : err.name,
      );
      endCallSession();
    }, onJoinChannelSuccess: (RtcConnection connection, int elapsed) {
      log.d(
        '[onJoinChannelSuccess] connection: ${connection.toJson()} elapsed: $elapsed Agora call Joined',
      );

      state = state.copyWith(
        callState: state.isHost ? CallState.ringing : CallState.connected,
        isJoined: true,
      );

      // If host starts the call, start the waiting timer for receiver
      if (state.isHost) {
        startWaitingForReceiverTimer();
        startRingingSound();
        switchSpeakerphone(value: true);
      } else {
        startTimer();
        stopRingingSound();
        ToastNotification.showSimpleNotification(
          title: "Call Joined successfully",
        );
      }
    }, onLeaveChannel: (RtcConnection connection, RtcStats stats) {
      log.d(
        '[onLeaveChannel] connection: ${connection.toJson()} stats: ${stats.toJson()}, Agora leave call',
      );
      ToastNotification.showSimpleNotification(title: "Call Ended.");

      state = state.copyWith(isJoined: false);
    }, onAudioRoutingChanged: (routing) {
      log.d(
        '[onAudioRoutingChanged] routing: $routing, Agora audio routing changed',
      );
    }, onUserJoined: (connectionInfo, userId, esc) {
      log.d(
          '[onUserJoined] connectionInfo: ${connectionInfo.toJson()} userId: $userId, Agora user joined');

      final username =
          state.isHost ? state.callerInfo?.name : state.receiverInfo?.name;

      state = state.copyWith(
        remoteUid: userId.toString(),
        userJoined: true,
      );

      // Cancel the waiting timer since the receiver has joined
      if (state.isHost) {
        stopRingingSound();
        startTimer();
        cancelWaitingForReceiverTimer();
        state = state.copyWith(callState: CallState.connected);
      }

      ToastNotification.showSimpleNotification(
        title:
            "${username != null && username.isEmpty ? "User" : username} joined",
      );
    }, onUserOffline: (connection, remoteUid, reason) {
      // When the other user leaves the call, end the call for this user as well
      log.d(
          '[onUserOffline] connection: ${connection.toJson()} remoteUid: $remoteUid reason: $reason, Agora user left');

      ToastNotification.showSimpleNotification(
          title: "Other user left the call");

      // End the call automatically when the other user disconnects
      endCallSession();
    }, onRemoteVideoStateChanged: (RtcConnection connection,
            int remoteUid,
            RemoteVideoState state,
            RemoteVideoStateReason reason,
            int elapsed) {
      log.d(
          '[onRemoteVideoStateChanged] connection: ${connection.toJson()} remoteUid: $remoteUid state: $state reason: $reason elapsed: $elapsed');

      final myCallViewSwitched = this.state.myCallViewSwitched;
      bool newOtherCallViewSwitched = this.state.otherCallViewSwitched;

      if (state == RemoteVideoState.remoteVideoStateStopped &&
          !myCallViewSwitched) {
        newOtherCallViewSwitched = true;
      } else if (state == RemoteVideoState.remoteVideoStateStopped &&
          myCallViewSwitched) {
        newOtherCallViewSwitched = true;
      } else if (state == RemoteVideoState.remoteVideoStateStarting &&
          newOtherCallViewSwitched) {
        newOtherCallViewSwitched = false;
      }

      this.state =
          this.state.copyWith(otherCallViewSwitched: newOtherCallViewSwitched);
    }, onUserMuteAudio: (connectionInfo, userId, isMuted) {
      log.d(
        '[onUserMuteAudio] connectionInfo: ${connectionInfo.toJson()} userId: $userId isMuted: $isMuted',
      );

      state = state.copyWith(isOtherMuted: !isMuted);
    });

    _rtcEngine?.registerEventHandler(_rtcEngineEventHandler!);
    await _rtcEngine?.enableAudio();
    await _rtcEngine?.setClientRole(role: ClientRoleType.clientRoleBroadcaster);
    await _rtcEngine?.setAudioProfile(
      profile: AudioProfileType.audioProfileDefault,
      scenario: AudioScenarioType.audioScenarioGameStreaming,
    );

    await joinChannel();
  }

  // Request permissions
  Future<void> requestPermissions() async {
    await [Permission.microphone, Permission.camera].request();
  }

  // Join channel
  Future<void> joinChannel() async {
    await _rtcEngine?.joinChannel(
      token: state.callInfo?.token ?? "",
      channelId: state.callInfo?.channel ?? "",
      uid: state.callInfo?.userId ?? 0,
      options: ChannelMediaOptions(
        channelProfile: _channelProfileType,
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
      ),
    );
  }

  // Start timer for waiting for receiver to join (1 minute)
  void startWaitingForReceiverTimer() {
    cancelWaitingForReceiverTimer(); // Cancel any existing timer

    _waitForReceiverTimer = Timer(const Duration(minutes: 1), () {
      // If the receiver hasn't joined after 1 minute, end the call with failed state
      if (!state.userJoined) {
        ToastNotification.showSimpleNotification(
          title: "Call timed out. Receiver did not answer.",
        );

        state = state.copyWith(callState: CallState.failed);
        endCallSession();
      }
    });
  }

  // Cancel the waiting timer
  void cancelWaitingForReceiverTimer() {
    _waitForReceiverTimer?.cancel();
    _waitForReceiverTimer = null;
  }

  // Leave channel
  Future<void> leaveChannel() async {
    await _rtcEngine?.leaveChannel();

    state = state.copyWith(
      isJoined: false,
      openMicrophone: true,
      muteMicrophone: false,
      muteAllRemoteAudio: false,
      enableSpeakerphone: true,
      playEffect: false,
      enableInEarMonitoring: false,
      recordingVolume: 100,
      playbackVolume: 100,
      inEarMonitoringVolume: 100,
    );
  }

  // Switch microphone
  Future<void> switchMicrophone() async {
    await _rtcEngine?.enableLocalAudio(!state.openMicrophone);

    state = state.copyWith(openMicrophone: !state.openMicrophone);
  }

  // Mute local audio stream
  Future<void> muteLocalAudioStream() async {
    await _rtcEngine?.muteLocalAudioStream(!state.muteMicrophone);

    state = state.copyWith(muteMicrophone: !state.muteMicrophone);
  }

  // Mute all remote audio streams
  Future<void> muteAllRemoteAudioStreams() async {
    await _rtcEngine?.muteAllRemoteAudioStreams(!state.muteAllRemoteAudio);

    state = state.copyWith(muteAllRemoteAudio: !state.muteAllRemoteAudio);
  }

  // Switch speakerphone
  Future<void> switchSpeakerphone({bool? value}) async {
    await _rtcEngine?.setEnableSpeakerphone(value ?? !state.enableSpeakerphone);

    state =
        state.copyWith(enableSpeakerphone: value ?? !state.enableSpeakerphone);
  }

  // End call session
  Future<void> endCallSession() async {
    if (_rtcEngineEventHandler == null) {
      return;
    }
    stopRingingSound();
    cancelWaitingForReceiverTimer(); // Make sure to cancel the waiting timer

    _rtcEngine?.unregisterEventHandler(_rtcEngineEventHandler!);
    await _rtcEngine?.leaveChannel();
    await _rtcEngine?.release();

    state = state.copyWith(isVideoEnabled: false);

    stopTimer();
    _rtcEngineEventHandler = null;
    Get.close(1);
  }

  // Start timer
  void startTimer({int? minutes, int? seconds}) async {
    int seconds0 = seconds ?? 0;
    int minutes0 = minutes ?? 0;
    int hours = 0;

    if (_timer != null) {
      stopTimer();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      seconds0++;
      if (seconds0 == 60) {
        seconds0 = 0;
        minutes0++;
      }
      if (minutes0 == 60) {
        minutes0 = 0;
        hours++;
      }

      state = state.copyWith(
        callTime: formatTime(hours, minutes0, seconds0),
      );
    });
  }

  // Stop timer
  void stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  // Format time
  String formatTime(int hours, int minutes, int seconds) {
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    if (hours == 0) {
      return "${twoDigits(minutes)}:${twoDigits(seconds)}";
    }
    return "${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}";
  }

  // Start video
  Future<void> startVideo() async {
    await _rtcEngine?.enableVideo();
    await _rtcEngine?.startPreview();

    state = state.copyWith(isVideoEnabled: true);
  }

  // Switch video camera
  Future<void> switchVideoCamera() async {
    await _rtcEngine?.switchCamera();

    state = state.copyWith(switchCamera: !state.switchCamera);
  }

  // Open video camera
  Future<void> openVideoCamera() async {
    final newOpenCamera = !state.openCamera;

    await _rtcEngine?.enableLocalVideo(newOpenCamera);

    state = state.copyWith(
      openCamera: newOpenCamera,
      isVideoEnabled: newOpenCamera,
    );
  }

  // Mute local video stream
  Future<void> muteLocalVideoStream() async {
    log.d(":::Muting video streaming::::");

    await _rtcEngine?.muteLocalVideoStream(!state.muteCamera);

    state = state.copyWith(muteCamera: !state.muteCamera);
  }

  // Update user info
  void updateAgoraState(Map<String, dynamic> data) {
    final caller = data["callerInfo"] ?? state.callerInfo;
    final receiver = data["receiverInfo"] ?? state.receiverInfo;

    state = state.copyWith(
      callerInfo: caller,
      receiverInfo: receiver,
      isHost: data["isHost"] ?? state.isHost,
      callInfo: data["callInfo"] ?? state.callInfo,
    );
  }

  void updateReceiverInfo(RecieverlUserInfo info) {
    state = state.copyWith(receiverInfo: info);
  }

  @override
  void dispose() {
    cancelWaitingForReceiverTimer();
    stopTimer();
    _rtcEngine?.unregisterEventHandler(_rtcEngineEventHandler!);
    _rtcEngine?.leaveChannel();
    _rtcEngine?.release();
    super.dispose();
  }

  Future<void> startCall({required RecieverlUserInfo receiverInfo}) async {
    // Generate unique channel name based on user IDs and timestamp
    final myId = HiveStorage.userId.toString();
    final otherId = receiverInfo.userId ?? '';
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final channelName = 'call_${myId}_${otherId}_$timestamp';

    // Generate random UID for this call
    final uid = generateRandomNineDigitNumber();

    // Fetch dynamic Agora token using therapist view model
    await ref.read(therapistsViewModelProvider.notifier).requestVideoToken(
          type: 'rtc',
          uid: uid.toString(),
          channel: channelName,
          publisher: 'publisher',
          ttlSeconds: 3600,
        );

    final tokenData = ref.read(therapistsViewModelProvider).videoToken;

    if (tokenData == null || tokenData.token == null) {
      ToastNotification.showSimpleNotification(
        title: "Failed to initialize call. Please try again.",
      );
      return;
    }

    final callInfo = CallInfo.fromJson({
      "appId": ApiConstants.agoraAppId,
      "channel": channelName,
      "token": tokenData.token,
      "userId": uid,
    });

    final profileInfo = ref.read(profileViewModelProvider).profileDetails;
    CallUserInfo callerInfo = CallUserInfo(
      name: HiveStorage.fullName.toString(),
      profileImageUrl: profileInfo?.images?.first ?? "",
    );

    updateAgoraState({
      "callInfo": callInfo,
      "isHost": true,
      "callerInfo": callerInfo,
      "receiverInfo": receiverInfo,
    });

    // Send call notification to receiver
    try {
      final receiverToken = await AppWriteServices.getUserToken(otherId);
      if (receiverToken != null && receiverToken.isNotEmpty) {
        await AppWriteServices.sendNotificationToOtherUser(
          notificationTitle: '${callerInfo.name} is calling...',
          notificationBody: 'Tap to answer',
          deviceToken: receiverToken,
          data: {
            'type': 'call',
            'callType': 'audio',
            'channel': channelName,
            'token': tokenData.token,
            'appId': ApiConstants.agoraAppId,
            'uid': uid.toString(),
            'callerId': myId,
            'callerName': callerInfo.name,
            'callerImage': callerInfo.profileImageUrl,
          },
        );
        log.d('Call notification sent to receiver');
      } else {
        log.w('Receiver has no device token, cannot send notification');
      }
    } catch (e) {
      log.e('Failed to send call notification: $e');
      // Continue with call anyway
    }

    initializeCall();
  }

  /// Called by the receiver when answering an incoming call
  void joinIncomingCall({
    required CallInfo callInfo,
    required CallUserInfo callerInfo,
  }) {
    final profileInfo = ref.read(profileViewModelProvider).profileDetails;
    RecieverlUserInfo receiverInfo = RecieverlUserInfo(
      name: HiveStorage.fullName.toString(),
      profileImageUrl: profileInfo?.images?.first ?? "",
    );

    updateAgoraState({
      "callInfo": callInfo,
      "isHost": false,
      "callerInfo": callerInfo,
      "receiverInfo": receiverInfo, // ✅ Receiver info also set
    });

    initializeCall();
  }

  int generateRandomNineDigitNumber() {
    int min = 100000000; // Smallest 9-digit number
    int max = 999999999; // Largest 9-digit number
    return Random().nextInt(max - min + 1) + min;
  }

  void playIncomingCallSound() {
    _ringingPlayer ??= AudioPlayer();

    if (!_isRinging) {
      _isRinging = true;

      // Load a different sound for incoming calls
      _ringingPlayer!
          .setAudioSource(AudioSource.asset('assets/sound/ringing_tone.mp3'));
      _ringingPlayer!.setVolume(1.0);
      _ringingPlayer!.setLoopMode(LoopMode.all);
      _ringingPlayer!.play();

      log.d('Incoming call sound started, Agora incoming');
    }
  }
}
