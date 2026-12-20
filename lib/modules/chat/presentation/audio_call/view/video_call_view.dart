import 'dart:math';

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/chat/domain/states/agora_state.dart';
import 'package:swipe/modules/chat/domain/audio_call_provider.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/therapist_view_model.dart';

class CallScreen extends HookConsumerWidget {
  const CallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agoraState = ref.watch(agoraProvider);
    final agoraNotifier = ref.read(agoraProvider.notifier);
    final state = ref.watch(therapistsViewModelProvider);
    final engine = agoraNotifier.agoraEngine;

    // Initialize the call when entering the screen
    useEffect(() {
      final meetingInfo = CallInfo.fromJson({
        "appId": ApiConstants.agoraAppId,
        "channel": ApiConstants.agoraChannel,
        "token": state.videoToken?.token ?? ApiConstants.agoraToken,
        "userId": state.videoToken?.uid ?? generateRandomNineDigitNumber(),
      });

      Future.microtask(() async {
        agoraNotifier.updateCallInfo(meetingInfo);
        await agoraNotifier.initializeCall();
      });

      // Cleanup Agora on widget dispose
      return () {
        agoraNotifier.endCallSession();
      };
    }, []);

    /// Builds the remote video view (other user)
    Widget buildRemoteVideo() {
      if (agoraState.userJoined && agoraState.remoteUid.isNotEmpty) {
        return AgoraVideoView(
          controller: VideoViewController.remote(
            rtcEngine: engine!,
            canvas: VideoCanvas(uid: int.tryParse(agoraState.remoteUid)),
            connection:
                RtcConnection(channelId: agoraState.callInfo?.channel ?? ""),
          ),
        );
      } else {
        return const Center(
          child: Text(
            'Waiting for the other user to join...',
            style: TextStyle(color: Colors.white),
          ),
        );
      }
    }

    /// Builds the local video preview (your camera)
    Widget buildLocalVideo() {
      if (agoraState.isVideoEnabled && engine != null) {
        return AgoraVideoView(
          controller: VideoViewController(
            rtcEngine: engine,
            canvas: const VideoCanvas(uid: 0),
          ),
        );
      } else {
        return const Center(
          child: Icon(Icons.videocam_off, color: Colors.white, size: 48),
        );
      }
    }

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: CustomText(
          text: 'Call: ${agoraState.callTime}',
          color: context.whiteColor,
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Remote video fills the screen
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: buildRemoteVideo(),
              ),
            ),

            // Local video (picture-in-picture)
            if (agoraState.isVideoEnabled)
              Positioned(
                top: 16,
                right: 16,
                width: 120,
                height: 180,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    color: Colors.grey[900],
                    child: buildLocalVideo(),
                  ),
                ),
              ),

            // Call controls
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: 16.h,
                  horizontal: 24.w,
                ),
                color: Colors.black.withValues(alpha: .3),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    // Mute microphone
                    IconButton(
                      icon: Icon(
                        agoraState.muteMicrophone ? Icons.mic_off : Icons.mic,
                        color: agoraState.muteMicrophone
                            ? Colors.red
                            : Colors.white,
                        size: 32,
                      ),
                      onPressed: () => agoraNotifier.muteLocalAudioStream(),
                    ),

                    // Speaker
                    IconButton(
                      icon: Icon(
                        agoraState.enableSpeakerphone
                            ? Icons.volume_up
                            : Icons.hearing,
                        color: agoraState.enableSpeakerphone
                            ? Colors.blue
                            : Colors.white,
                        size: 32.sp,
                      ),
                      onPressed: () => agoraNotifier.switchSpeakerphone(),
                    ),

                    // Toggle video
                    IconButton(
                      icon: Icon(
                        agoraState.isVideoEnabled
                            ? Icons.videocam
                            : Icons.videocam_off,
                        color: agoraState.isVideoEnabled
                            ? Colors.blue
                            : Colors.white,
                        size: 32.sp,
                      ),
                      onPressed: () async {
                        if (agoraState.isVideoEnabled) {
                          await agoraNotifier.openVideoCamera();
                        } else {
                          await agoraNotifier.startVideo();
                        }
                      },
                    ),

                    // Switch camera
                    if (agoraState.isVideoEnabled)
                      IconButton(
                        icon: Icon(
                          Icons.flip_camera_ios,
                          color: Colors.white,
                          size: 32.sp,
                        ),
                        onPressed: () => agoraNotifier.switchVideoCamera(),
                      ),

                    // End call
                    IconButton(
                      icon: Icon(
                        Icons.call_end,
                        color: Colors.red,
                        size: 36.sp,
                      ),
                      onPressed: () => agoraNotifier.endCallSession(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  int generateRandomNineDigitNumber() {
    int min = 100000000; // Smallest 9-digit number
    int max = 999999999; // Largest 9-digit number
    return Random().nextInt(max - min + 1) + min;
  }
}
