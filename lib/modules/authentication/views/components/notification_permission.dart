// notification_permission_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/onboarding_notification_update_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/permissions_checker.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class NotificationPermissionScreen extends HookConsumerWidget {
  final bool isFromSocialAuth;
  const NotificationPermissionScreen({
    super.key,
    this.isFromSocialAuth = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final isLoading = state.isPatchingNotifications;
    final permissionNotifier = ref.read(permissionCheckerProvider.notifier);

    // ✅ Trigger permission check on mount
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        LoggerService.logInfo("🔍 Checking notification permission...");
        await permissionNotifier
            .checkPermissions([PermissionType.notification]);
      });
      return null;
    }, []);

    final permissions = ref.watch(permissionCheckerProvider);
    final bool isGranted = permissions[PermissionType.notification] ?? false;

    // ✅ Local navigation handler
    Future<void> goToNextScreen() async {
      try {
        LoggerService.logInfo("➡️ Navigating to createLocationScreen...");
        await LocalDataHandler.storeData(
          itemKey: LocalDataString.lastOnboardingPath,
          data: Routes.createLocationScreen,
        );
        Get.toNamed(
          Routes.createLocationScreen,
          arguments: isFromSocialAuth,
        );
      } catch (e, s) {
        LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'NotificationPermissionScreen -> _goToNextScreen',
        );
        ToastNotification.showSimpleNotification(
          title: 'Navigation error. Please try again.',
        );
      }
    }

    // ✅ Request and sync notification permission
    Future<void> enableNotifications() async {
      try {
        LoggerService.logInfo("🔔 Starting onboarding notification sync...");
        await ref.read(onboardingNotificationUpdateProvider.future);

        LoggerService.logInfo("✅ Sync complete, navigating...");
        await goToNextScreen();
      } catch (e, s) {
        LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'NotificationPermissionScreen -> _enableNotifications',
        );
        ToastNotification.showSimpleNotification(
          title: 'Failed to enable notifications.',
        );
      }
    }

    return Scaffold(
      backgroundColor: context.pageBackgroundColor,
      body: SafeArea(
        bottom: false,
        child: SizedBox(
          height: context.deviceHeight,
          width: context.deviceWidth,
          child: Stack(
            children: [
              /// 🖼 Background base design
              Column(
                children: [
                  const Expanded(child: SizedBox()),
                  Image.asset(
                    AppImage.pageBaseDesign,
                    height: context.isSmallDevice ? 180 : 200,
                    fit: BoxFit.fill,
                    width: double.infinity,
                  ),
                ],
              ),

              /// 📱 Foreground content
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(AppImage.bellIcon, height: 60.sp),
                      addVerticalSpacing(20),

                      CustomText(
                        text: "Never miss a message",
                        fontFamily: "Lato",
                        weight: FontWeight.w700,
                        color: context.textWhiteColor,
                        letterSpacing: context.isSmallDevice ? -1.6 : -2.5,
                        letterHeight: 0.8,
                        size: HelperFunctions.isTabletDevice(context)
                            ? 24.sp
                            : context.isSmallDevice
                                ? 32.sp
                                : 52.sp,
                      ),
                      addVerticalSpacing(15),

                      CustomText(
                        text:
                            "We’ll keep you updated on new matches and messages.",
                        fontFamily: "Lato",
                        color: context.textWhiteColor,
                        letterHeight: 1.2,
                        size: HelperFunctions.isTabletDevice(context)
                            ? 12.sp
                            : context.isSmallDevice
                                ? 15.sp
                                : 17.sp,
                      ),
                      addVerticalSpacing(70.h),

                      /// 🟢 Enable Notifications button
                      SwipeButton(
                        width: 1.sw,
                        textSize: 14.sp,
                        text: isGranted
                            ? "Notifications enabled"
                            : "Enable notifications",
                        color: context.secondaryColor,
                        textColor: context.blackColor,
                        loading: isLoading,
                        onClick: () async {
                          if (!isGranted) {
                            await enableNotifications();
                            await permissionNotifier.checkPermissions(
                              [PermissionType.notification],
                            );
                          } else {
                            await goToNextScreen();
                          }
                        },
                      ),
                      addVerticalSpacing(30),

                      /// ⚪️ “Not now” button (visible only if permission granted or skipped)
                      AnimatedOpacity(
                        opacity: isGranted ? 1 : 0.6,
                        duration: const Duration(milliseconds: 600),
                        child: Align(
                          alignment: Alignment.center,
                          child: CustomTextButton(
                            text: "Not now",
                            color: context.textWhiteColor,
                            weight: FontWeight.w600,
                            textSize: HelperFunctions.isTabletDevice(context)
                                ? 14.sp
                                : 16.sp,
                            onClick: goToNextScreen,
                          ),
                        ),
                      ),
                      addVerticalSpacing(100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// // notification_permission_screen.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/svg.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/config/route/app_router.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/local_data/local_data_exporter.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/utils/toast_service.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/authentication/others/onboarding/data/patch_requests/provider/onboarding_notification_update_provider.dart';
// import 'package:swipe/modules/authentication/others/shared/riverpod/permissions_checker.dart';
// import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

// class NotificationPermissionScreen extends HookConsumerWidget {
//   final bool isFromSocialAuth;
//   const NotificationPermissionScreen({
//     super.key,
//     this.isFromSocialAuth = false,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final state = ref.watch(profileViewModelProvider);
//     final isLoading = state.isPatchingNotifications;

//     // Check permission on mount
//     useEffect(() {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         ref.read(permissionCheckerProvider.notifier).checkPermissions([
//           Permission.notification,
//         ]);
//       });
//       return null;
//     }, []);

//     final permissions = ref.watch(permissionCheckerProvider);
//     final isGranted = permissions[Permission.notification] ?? false;

//     return Scaffold(
//       backgroundColor: context.pageBackgroundColor,
//       body: SafeArea(
//         bottom: false,
//         child: SizedBox(
//           height: context.deviceHeight,
//           width: context.deviceWidth,
//           child: Stack(
//             children: [
//               Column(
//                 children: [
//                   const Expanded(child: SizedBox()),
//                   Image.asset(
//                     AppImage.pageBaseDesign,
//                     height: context.isSmallDevice ? 180 : 200,
//                     fit: BoxFit.fill,
//                     width: double.infinity,
//                   ),
//                 ],
//               ),
//               Positioned.fill(
//                 child: Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 30.w),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       SvgPicture.asset(AppImage.bellIcon, height: 60.sp),
//                       addVerticalSpacing(20),
//                       CustomText(
//                         text: "Never miss a message",
//                         fontFamily: "Lato",
//                         weight: FontWeight.w700,
//                         color: context.textWhiteColor,
//                         letterSpacing: context.isSmallDevice ? -1.6 : -2.5,
//                         letterHeight: 0.8,
//                         size: HelperFunctions.isTabletDevice(context)
//                             ? 24.sp
//                             : context.isSmallDevice
//                                 ? 32.sp
//                                 : 52.sp,
//                       ),
//                       addVerticalSpacing(15),
//                       CustomText(
//                         text:
//                             "We will keep you updated on new matches and messages.",
//                         fontFamily: "Lato",
//                         color: context.textWhiteColor,
//                         letterHeight: 1.2,
//                         size: HelperFunctions.isTabletDevice(context)
//                             ? 12.sp
//                             : context.isSmallDevice
//                                 ? 15.sp
//                                 : 17.sp,
//                       ),
//                       addVerticalSpacing(70.h),

//                       SwipeButton(
//                         width: 1.sw,
//                         textSize: 14.sp,
//                         text: "Enable notification",
//                         color: context.secondaryColor,
//                         textColor: context.blackColor,
//                         loading: isLoading,
//                         onClick: () async {
//                           try {
//                             log.d("Starting onboarding notification sync...");
//                             await ref.read(
//                                 onboardingNotificationUpdateProvider.future);
//                             log.d("Sync complete, navigating...");
//                             await LocalDataHandler.storeData(
//                               itemKey: LocalDataString.lastOnboardingPath,
//                               data: Routes.createLocationScreen,
//                             );
//                             Get.toNamed(
//                               Routes.createLocationScreen,
//                               arguments: isFromSocialAuth,
//                             );
//                           } catch (e, st) {
//                             LoggerService.logError(
//                               error: e,
//                               stackTrace: st,
//                               reason:
//                                   'NotificationPermissionScreen -> Enable notification',
//                             );
//                             ToastNotification.showSimpleNotification(
//                               title: 'Failed to enable notifications.',
//                             );
//                           }
//                         },
//                       ),

//                       addVerticalSpacing(30),

//                       // 🟡 “Not now” button (only visible if granted)
//                       AnimatedOpacity(
//                         opacity: isGranted ? 1 : 0,
//                         duration: const Duration(milliseconds: 800),
//                         child: Align(
//                           alignment: Alignment.center,
//                           child: CustomTextButton(
//                             text: "Not now",
//                             color: context.textWhiteColor,
//                             weight: FontWeight.w600,
//                             textSize: HelperFunctions.isTabletDevice(context)
//                                 ? 14.sp
//                                 : 16.sp,
//                             onClick: () {
//                               Get.toNamed(
//                                 Routes.createLocationScreen,
//                                 arguments: isFromSocialAuth,
//                               );
//                             },
//                           ),
//                         ),
//                       ),
//                       addVerticalSpacing(100),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
