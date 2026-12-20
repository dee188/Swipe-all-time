import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/chat/domain/audio_call_provider.dart';
import 'package:swipe/modules/chat/presentation/audio_call/widget/call_action_box.dart';

class IncomingCallView extends ConsumerWidget {
  const IncomingCallView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agoraState = ref.watch(agoraProvider);
    final agoraNotifier = ref.read(agoraProvider.notifier);

    final caller = agoraState.callerInfo;
    final callInfo = agoraState.callInfo;

    return Scaffold(
      body: Container(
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
              Color(0xFFD1A8EE),
              Color(0xFF32174C),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              children: [
                addVerticalSpacing(AppSpacing.xxLarge),
                const SwipeBorderBackButton(),
                addVerticalSpacing(AppSpacing.xxLarge),
                // Caller profile image
                Container(
                  height: 95,
                  width: 95,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    image: DecorationImage(
                      image: caller?.profileImageUrl != null &&
                              caller!.profileImageUrl.isNotEmpty
                          ? NetworkImage(caller.profileImageUrl)
                          : AssetImage(AppImage.user) as ImageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                addVerticalSpacing(AppSpacing.medium),
                // Caller name
                CustomText(
                  text: caller?.name.isNotEmpty == true
                      ? caller!.name
                      : "Unknown Caller",
                  overflow: TextOverflow.ellipsis,
                  size: 32,
                  color: Colors.white,
                  fontFamily: "Lato",
                ),
                addVerticalSpacing(AppSpacing.xSmall),
                CustomText(
                  text: "Incoming Call...",
                  overflow: TextOverflow.ellipsis,
                  size: 21,
                  color: Colors.white.withValues(alpha: 0.6),
                  fontFamily: "Lato",
                ),
              ],
            ),
            Stack(
              children: [
                Image.asset(AppImage.callShape),
                Positioned.fill(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          // Decline button
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  agoraNotifier.endCallSession();
                                  Navigator.of(context).pop();
                                },
                                child: CallActionBox(
                                  svgPath: AppImage.callEndIcon,
                                  color: HexColor("#E10000"),
                                  iconColor: Colors.white,
                                  radius: 37.r,
                                  iconSize: 16.sp,
                                ),
                              ),
                              addVerticalSpacing(AppSpacing.xSmall),
                              const CustomText(
                                text: "Decline",
                                size: 12,
                                color: Colors.white,
                                fontFamily: "Lato",
                              )
                            ],
                          ),
                          // Accept button
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              GestureDetector(
                                onTap: () {
                                  if (callInfo != null && caller != null) {
                                    agoraNotifier.joinIncomingCall(
                                      callInfo: callInfo,
                                      callerInfo: caller,
                                    );
                                  }
                                },
                                child: CallActionBox(
                                  svgPath: AppImage.callOutIcon,
                                  color: HexColor("#67CE67"),
                                  iconColor: Colors.white,
                                  radius: 37,
                                  iconSize: 26,
                                ),
                              ),
                              addVerticalSpacing(AppSpacing.xSmall),
                              const CustomText(
                                text: "Accept",
                                size: 12,
                                color: Colors.white,
                                fontFamily: "Lato",
                              )
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
