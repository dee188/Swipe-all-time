// Enums
enum CallState {
  calling,
  ringing,
  connected,
  redialling,
  disconnected,
  failed,
  idle,
}

// Models
class CallUserInfo {
  final String name;
  final String profileImageUrl;

  const CallUserInfo({
    required this.name,
    required this.profileImageUrl,
  });
}

class RecieverlUserInfo {
  final String name;
  final String profileImageUrl;
  final String? userId;

  const RecieverlUserInfo({
    required this.name,
    required this.profileImageUrl,
    this.userId,
  });
}

class CallInfo {
  final String? appId;
  final String? channel;
  final String? token;
  final int? userId;

  const CallInfo({
    this.appId,
    this.channel,
    this.token,
    this.userId,
  });

  CallInfo.fromJson(Map<String, dynamic> json)
      : appId = json['appId'],
        channel = json['channel'],
        token = json['token'],
        userId = json['userId'];

  Map<String, dynamic> toJson() => {
        'appId': appId,
        'channel': channel,
        'token': token,
        'userId': userId,
      };
}

// State classes
class AgoraState {
  final CallState callState;
  final bool isJoined;
  final bool openMicrophone;
  final bool muteMicrophone;
  final bool enableInEarMonitoring;
  final bool isHost;
  final bool muteAllRemoteAudio;
  final bool isReadyPreview;
  final bool enableSpeakerphone;
  final bool amLarge;
  final bool isVideoEnabled;
  final bool switchCamera;
  final bool switchRender;
  final bool myCallViewSwitched;
  final bool otherCallViewSwitched;
  final bool openCamera;
  final bool muteCamera;
  final bool isBroadcaster;
  final bool isStartedMediaRecording;
  final bool playEffect;
  final bool isOtherMuted;
  final bool userJoined;
  final bool isSetDefaultAudioRouteToSpeakerphone;
  final double recordingVolume;
  final double playbackVolume;
  final double inEarMonitoringVolume;
  final String callTime;
  final String remoteUid;
  final CallUserInfo? callerInfo;
  final RecieverlUserInfo? receiverInfo;
  final CallInfo? callInfo;

  AgoraState({
    this.callState = CallState.idle,
    this.isJoined = false,
    this.openMicrophone = true,
    this.muteMicrophone = false,
    this.enableInEarMonitoring = false,
    this.isHost = true,
    this.muteAllRemoteAudio = false,
    this.isReadyPreview = false,
    this.enableSpeakerphone = true,
    this.amLarge = true,
    this.isVideoEnabled = false,
    this.switchCamera = true,
    this.switchRender = true,
    this.myCallViewSwitched = false,
    this.otherCallViewSwitched = false,
    this.openCamera = true,
    this.muteCamera = false,
    this.isBroadcaster = true,
    this.isStartedMediaRecording = true,
    this.playEffect = false,
    this.isOtherMuted = false,
    this.userJoined = false,
    this.isSetDefaultAudioRouteToSpeakerphone = false,
    this.recordingVolume = 100.0,
    this.playbackVolume = 100.0,
    this.inEarMonitoringVolume = 100.0,
    this.callTime = "00:00",
    this.remoteUid = "",
    this.callerInfo = const CallUserInfo(name: "", profileImageUrl: ""),
    this.receiverInfo = const RecieverlUserInfo(name: "", profileImageUrl: ""),
    this.callInfo = const CallInfo(),
  });

  AgoraState copyWith({
    CallState? callState,
    bool? isJoined,
    bool? openMicrophone,
    bool? muteMicrophone,
    bool? enableInEarMonitoring,
    bool? isHost,
    bool? muteAllRemoteAudio,
    bool? isReadyPreview,
    bool? enableSpeakerphone,
    bool? amLarge,
    bool? isVideoEnabled,
    bool? switchCamera,
    bool? switchRender,
    bool? myCallViewSwitched,
    bool? otherCallViewSwitched,
    bool? openCamera,
    bool? muteCamera,
    bool? isBroadcaster,
    bool? isStartedMediaRecording,
    bool? playEffect,
    bool? isOtherMuted,
    bool? userJoined,
    bool? isSetDefaultAudioRouteToSpeakerphone,
    double? recordingVolume,
    double? playbackVolume,
    double? inEarMonitoringVolume,
    String? callTime,
    String? remoteUid,
    CallUserInfo? callerInfo,
    RecieverlUserInfo? receiverInfo,
    CallInfo? callInfo,
  }) {
    return AgoraState(
      callState: callState ?? this.callState,
      isJoined: isJoined ?? this.isJoined,
      openMicrophone: openMicrophone ?? this.openMicrophone,
      muteMicrophone: muteMicrophone ?? this.muteMicrophone,
      enableInEarMonitoring:
          enableInEarMonitoring ?? this.enableInEarMonitoring,
      isHost: isHost ?? this.isHost,
      muteAllRemoteAudio: muteAllRemoteAudio ?? this.muteAllRemoteAudio,
      isReadyPreview: isReadyPreview ?? this.isReadyPreview,
      enableSpeakerphone: enableSpeakerphone ?? this.enableSpeakerphone,
      amLarge: amLarge ?? this.amLarge,
      isVideoEnabled: isVideoEnabled ?? this.isVideoEnabled,
      switchCamera: switchCamera ?? this.switchCamera,
      switchRender: switchRender ?? this.switchRender,
      myCallViewSwitched: myCallViewSwitched ?? this.myCallViewSwitched,
      otherCallViewSwitched:
          otherCallViewSwitched ?? this.otherCallViewSwitched,
      openCamera: openCamera ?? this.openCamera,
      muteCamera: muteCamera ?? this.muteCamera,
      isBroadcaster: isBroadcaster ?? this.isBroadcaster,
      isStartedMediaRecording:
          isStartedMediaRecording ?? this.isStartedMediaRecording,
      playEffect: playEffect ?? this.playEffect,
      isOtherMuted: isOtherMuted ?? this.isOtherMuted,
      userJoined: userJoined ?? this.userJoined,
      isSetDefaultAudioRouteToSpeakerphone:
          isSetDefaultAudioRouteToSpeakerphone ??
              this.isSetDefaultAudioRouteToSpeakerphone,
      recordingVolume: recordingVolume ?? this.recordingVolume,
      playbackVolume: playbackVolume ?? this.playbackVolume,
      inEarMonitoringVolume:
          inEarMonitoringVolume ?? this.inEarMonitoringVolume,
      callTime: callTime ?? this.callTime,
      remoteUid: remoteUid ?? this.remoteUid,
      callerInfo: callerInfo ?? this.callerInfo,
      receiverInfo: receiverInfo ?? this.receiverInfo,
      callInfo: callInfo ?? this.callInfo,
    );
  }
}
