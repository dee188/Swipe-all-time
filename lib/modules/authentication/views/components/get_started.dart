import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/local_data/text_controller_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';

class GetStartedView extends HookConsumerWidget {
  final bool isFromSocialAuth;
  const GetStartedView({super.key, this.isFromSocialAuth = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(textControllersProvider.notifier).initializeTextController(
          [
            TextControllerStrings.fullName,
            TextControllerStrings.occupation,
          ],
        );
      });
      return null;
    }, []);

    bool isDarkMode = context.isDarkMode;

    return PopScope(
      canPop: false, // prevent default pop; we decide after confirmation
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return; // already popped by the system
        final shouldLeave = await _showLeaveConfirmationSheet(context);
        if (shouldLeave == true) {
          // Allow leaving this page
          if (Get.key.currentState?.canPop() == true) {
            Get.back();
          } else {
            // If this is the first route, navigate to a safe fallback
            Get.offAllNamed(Routes.dashboardScreen);
          }
        }
      },
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        resizeToAvoidBottomInset: false,
        body: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              _BackgroundShape(isDarkMode: isDarkMode),
              _ContentSection(
                isDarkMode: isDarkMode,
                isFromSocialAuth: isFromSocialAuth,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet confirmation
Future<bool?> _showLeaveConfirmationSheet(BuildContext context) async {
  return showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: false,
    backgroundColor: context.backgroundColor,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
    ),
    builder: (ctx) {
      return Padding(
        padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 20.h),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40.w,
              height: 4.h,
              margin: EdgeInsets.only(bottom: 16.h),
              decoration: BoxDecoration(
                color: context.textGreyColor.withValues(alpha: .3),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text: "Leave this page?",
                weight: FontWeight.w700,
                size: 18.sp,
              ),
            ),
            addVerticalSpacing(8),
            Align(
              alignment: Alignment.centerLeft,
              child: CustomText(
                text:
                    "Are you sure you want to leave this page? Any unsaved progress may be lost.",
                color: context.textGreyColor,
                size: 14.sp,
                letterHeight: 1.2,
              ),
            ),
            addVerticalSpacing(20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(ctx).pop(false),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                          color: context.textGreyColor.withValues(alpha: .3)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    child: CustomText(
                      text: "Stay",
                      weight: FontWeight.w600,
                      size: 14.sp,
                    ),
                  ),
                ),
                addHorizontalSpacing(12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.secondaryColor,
                      foregroundColor: context.blackColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                    ),
                    child: CustomText(
                      text: "Leave",
                      weight: FontWeight.w700,
                      size: 14.sp,
                      color: context.blackColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _BackgroundShape extends StatelessWidget {
  final bool isDarkMode;
  const _BackgroundShape({required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Image.asset(
        isDarkMode ? AppImage.bottomShapeBlack : AppImage.bottomShapeWhite,
        width: double.infinity,
      ),
    );
  }
}

class _ContentSection extends StatelessWidget {
  final bool isDarkMode;
  final bool isFromSocialAuth;
  const _ContentSection({
    required this.isDarkMode,
    required this.isFromSocialAuth,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:
          EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _AvatarRow(isDarkMode: isDarkMode),
          addVerticalSpacing(10),
          _IntroText(),
          addVerticalSpacing(40),
          SwipeButton(
            width: 200,
            text: "Get started",
            textColor: context.buttonTextColor,
            onClick: (isFromSocialAuth == true)
                ? () {
                    Get.offNamed(Routes.dobSelectionScreen);
                    LocalDataHandler.storeData(
                      itemKey: LocalDataString.lastOnboardingPath,
                      data: Routes.dobSelectionScreen,
                    );
                  }
                : () {
                    Get.toNamed(Routes.fullNameScreen);
                  },
          ),
          addVerticalSpacing(80.h),
        ],
      ),
    );
  }
}

class _AvatarRow extends StatelessWidget {
  final bool isDarkMode;
  const _AvatarRow({required this.isDarkMode});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Image.asset(
          isDarkMode ? AppImage.avatarOneBlack : AppImage.avatarOne,
          height: context.isSmallDevice ? 50 : 60,
        ),
        addHorizontalSpacing(15),
        Image.asset(
          isDarkMode ? AppImage.avatarTwoBlack : AppImage.avatarTwo,
          height: context.isSmallDevice ? 50 : 60,
        ),
        addHorizontalSpacing(15),
        Image.asset(
          isDarkMode ? AppImage.avatarThreeBlack : AppImage.avatarThree,
          height: context.isSmallDevice ? 60 : 70,
        ),
      ],
    );
  }
}

class _IntroText extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Let’s set up your profile",
          size: HelperFunctions.isTabletDevice(context)
              ? 25
              : context.isSmallDevice
                  ? 40
                  : 48,
          fontFamily: "Lato",
          weight: FontWeight.w700,
          letterHeight: 1.1,
          letterSpacing: -1,
        ),
        addVerticalSpacing(10),
        SizedBox(
          width: 277.w,
          child: CustomText(
            text: "We use tracking to improve your experience.",
            size: HelperFunctions.isTabletDevice(context) ? 12 : 17,
            color: context.textGreyColor,
            letterHeight: 1.2,
            letterSpacing: -1,
          ),
        ),
      ],
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/config/route/app_router.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/local_data/local_data_exporter.dart';
// import 'package:swipe/core/local_data/text_controller_constants.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/modules/authentication/others/shared/riverpod/text_controllers.dart';

// class GetStartedView extends HookConsumerWidget {
//   final bool isFromSocialAuth;
//   const GetStartedView({super.key, this.isFromSocialAuth = false});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     useEffect(() {
//       WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) {
//         ref.read(textControllersProvider.notifier).initializeTextController(
//           [
//             TextControllerStrings.fullName,
//             TextControllerStrings.occupation,
//           ],
//         );
//       });

//       return null;
//     }, []);
//     bool isDarkMode = context.isDarkMode;

//     return Scaffold(
//       backgroundColor: context.backgroundColor,
//       resizeToAvoidBottomInset: false,
//       body: SafeArea(
//         bottom: false,
//         child: Stack(
//           children: [
//             _BackgroundShape(isDarkMode: isDarkMode),
//             _ContentSection(
//               isDarkMode: isDarkMode,
//               isFromSocialAuth: isFromSocialAuth,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _BackgroundShape extends StatelessWidget {
//   final bool isDarkMode;
//   const _BackgroundShape({required this.isDarkMode});

//   @override
//   Widget build(BuildContext context) {
//     return Align(
//       alignment: Alignment.bottomCenter,
//       child: Image.asset(
//         isDarkMode ? AppImage.bottomShapeBlack : AppImage.bottomShapeWhite,
//         width: double.infinity,
//       ),
//     );
//   }
// }

// class _ContentSection extends StatelessWidget {
//   final bool isDarkMode;
//   final bool isFromSocialAuth;
//   const _ContentSection({
//     required this.isDarkMode,
//     required this.isFromSocialAuth,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding:
//           EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           _AvatarRow(isDarkMode: isDarkMode),
//           addVerticalSpacing(10),
//           _IntroText(),
//           addVerticalSpacing(40),
//           SwipeButton(
//             width: 200,
//             text: "Get started",
//             textColor: context.buttonTextColor,
//             onClick: (isFromSocialAuth == true)
//                 ? () {
//                     Get.offNamed(Routes.dobSelectionScreen);
//                     LocalDataHandler.storeData(
//                       itemKey: LocalDataString.lastOnboardingPath,
//                       data: Routes.dobSelectionScreen,
//                     );
//                   }
//                 : () {
//                     Get.toNamed(Routes.fullNameScreen);
//                   },
//           ),
//           addVerticalSpacing(80.h),
//         ],
//       ),
//     );
//   }
// }

// class _AvatarRow extends StatelessWidget {
//   final bool isDarkMode;
//   const _AvatarRow({required this.isDarkMode});

//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.start,
//       crossAxisAlignment: CrossAxisAlignment.end,
//       children: [
//         Image.asset(
//           isDarkMode ? AppImage.avatarOneBlack : AppImage.avatarOne,
//           height: context.isSmallDevice ? 50 : 60,
//         ),
//         addHorizontalSpacing(15),
//         Image.asset(
//           isDarkMode ? AppImage.avatarTwoBlack : AppImage.avatarTwo,
//           height: context.isSmallDevice ? 50 : 60,
//         ),
//         addHorizontalSpacing(15),
//         Image.asset(
//           isDarkMode ? AppImage.avatarThreeBlack : AppImage.avatarThree,
//           height: context.isSmallDevice ? 60 : 70,
//         ),
//       ],
//     );
//   }
// }

// class _IntroText extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         CustomText(
//           text: "Let’s set up your profile",
//           size: HelperFunctions.isTabletDevice(context)
//               ? 25
//               : context.isSmallDevice
//                   ? 40
//                   : 48,
//           fontFamily: "Lato",
//           weight: FontWeight.w700,
//           letterHeight: 1.1,
//           letterSpacing: -1,
//         ),
//         addVerticalSpacing(10),
//         SizedBox(
//           width: 277.w,
//           child: CustomText(
//             text: "We use tracking to improve your experience.",
//             size: HelperFunctions.isTabletDevice(context) ? 12 : 17,
//             color: context.textGreyColor,
//             letterHeight: 1.2,
//             letterSpacing: -1,
//           ),
//         ),
//       ],
//     );
//   }
// }
