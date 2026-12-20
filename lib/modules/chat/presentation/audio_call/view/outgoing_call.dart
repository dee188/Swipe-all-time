import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/chat/domain/states/agora_state.dart';
import 'package:swipe/modules/chat/domain/audio_call_provider.dart';
import 'package:swipe/modules/chat/presentation/audio_call/widget/call_action_box.dart';

class OutgoingCallView extends HookConsumerWidget {
  final RecieverlUserInfo receiverInfo;

  const OutgoingCallView({
    super.key,
    required this.receiverInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agoraState = ref.watch(agoraProvider);
    final agoraNotifier = ref.read(agoraProvider.notifier);

    final bool isHost = agoraState.isHost;
    // 🔹 Automatically start the call (with receiver info)
    useEffect(() {
      Future.microtask(() async {
        if (agoraState.callInfo == null ||
            (agoraState.callInfo?.channel?.isEmpty ?? true)) {
          agoraNotifier.startCall(receiverInfo: receiverInfo);
        }
      });
      return null;
    }, []);

    // 🔹 Determine which user info to show
    final String? imageUrl = isHost
        ? agoraState.receiverInfo?.profileImageUrl
        : agoraState.callerInfo?.profileImageUrl;

    final String displayName = isHost
        ? agoraState.receiverInfo?.name ?? ""
        : agoraState.callerInfo?.name ?? "";

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: HexColor("#32174C"),
          elevation: 0,
        ),
      ),
      body: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          await agoraNotifier.endCallSession();
        },
        child: Container(
          height: context.deviceHeight,
          width: context.deviceWidth,
          padding: EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding,
          ),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF32174C),
                Color(0xFFD1A8EE),
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 🟣 Caller info section
              Column(
                children: [
                  addVerticalSpacing(AppSpacing.large),
                  const SwipeBorderBackButton(),
                  addVerticalSpacing(AppSpacing.xxLarge),

                  // Profile image
                  CircleAvatar(
                    radius: 60.r,
                    backgroundColor: Colors.white24,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(100),
                      child: SwipeImageWidget(
                        imageUrl: imageUrl ?? "",
                        usePlaceholder: true,
                      ),
                    ),
                  ),

                  addVerticalSpacing(AppSpacing.medium),

                  // Display name
                  CustomText(
                    text: displayName.isNotEmpty ? displayName : "Calling...",
                    overflow: TextOverflow.ellipsis,
                    size: 28,
                    color: Colors.white,
                    fontFamily: "Lato",
                  ),

                  addVerticalSpacing(AppSpacing.small),

                  // Call status
                  CustomText(
                    text: _getCallStatusText(agoraState.callState),
                    overflow: TextOverflow.ellipsis,
                    size: 20.sp,
                    color: Colors.white.withValues(alpha: .7),
                    fontFamily: "Lato",
                  ),
                ],
              ),

              // 🟣 Call controls section
              Stack(
                children: [
                  Image.asset(AppImage.callShape),
                  Positioned.fill(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: context.isSmallDevice ? 70 : 86,
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 30),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(40),
                            color: Colors.white.withValues(alpha: .55),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // 🔊 Speaker toggle
                              CallActionBox(
                                svgPath: agoraState.enableSpeakerphone
                                    ? AppImage.volumeHighIcon
                                    : AppImage.volumeLowIcon,
                                iconSize: 14.sp,
                                onTapped: () {
                                  agoraNotifier.switchSpeakerphone();
                                },
                              ),

                              // 🎙️ Mute/unmute mic
                              CallActionBox(
                                svgPath: agoraState.muteMicrophone
                                    ? AppImage.micMuteIcon
                                    : AppImage.micIcon,
                                onTapped: () {
                                  agoraNotifier.muteLocalAudioStream();
                                },
                              ),

                              // ❌ End call
                              CallActionBox(
                                svgPath: AppImage.callIcon,
                                color: HexColor("#E10000"),
                                iconColor: Colors.white,
                                onTapped: () async {
                                  await agoraNotifier.endCallSession();
                                  if (context.mounted) Navigator.pop(context);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔵 Helper: Convert call state to friendly text
  String _getCallStatusText(CallState state) {
    switch (state) {
      case CallState.calling:
        return "Calling...";
      case CallState.ringing:
        return "Ringing...";
      case CallState.connected:
        return "Connected";
      case CallState.disconnected:
        return "Call Ended";
      case CallState.failed:
        return "Failed";
      case CallState.redialling:
        return "Reconnecting...";
      default:
        return "Idle";
    }
  }
}
