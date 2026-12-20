import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/permissions_checker.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

class LocationCreationScreen extends HookConsumerWidget {
  final bool isFromSocialAuth;
  const LocationCreationScreen({
    super.key,
    this.isFromSocialAuth = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneVerification = ref.read(phoneVerificationProvider.notifier);
    final authViewState = ref.watch(authViewModelProvider);
    final permissionNotifier = ref.read(permissionCheckerProvider.notifier);

    // 🔹 Set global context and trigger location permission check once
    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        ref.read(globalBuildContextProvider.notifier).state = context;
        LoggerService.logInfo("📍 Checking location permission...");
        await permissionNotifier.checkPermissions([PermissionType.location]);
      });
      return null;
    }, []);

    final permissions = ref.watch(permissionCheckerProvider);
    final isLocationGranted = permissions[PermissionType.location] ?? false;

    // 🔹 Button state helper (for preview / update mode)
    final buttonState = ref.watch(buttonEventsHelperProvider);
    final fromPreview =
        buttonState.buttonActionType["locationUpdate"] == "fromPreview";

    // 🔹 React to changes in Auth state (success/error feedback)
    ref.listen<AuthViewState>(
      authViewModelProvider,
      (previous, next) {
        if (next.successMessage != null && !next.isUpdatingLocation) {
          ToastNotification.showSimpleNotification(title: next.successMessage!);
          LoggerService.logInfo("✅ Location update success");
          Get.close(3);
          if (!fromPreview) {
            Get.offNamed(
              Routes.getStartedScreen,
              arguments: isFromSocialAuth,
            );
          }
        }

        if (next.errorMessage != null && !next.isUpdatingLocation) {
          ToastNotification.showCustomNotification(
            context,
            isSuccess: false,
            subTitle: next.errorMessage!,
            title: 'Error!',
          );
          LoggerService.logError(
            error: next.errorMessage,
            reason: 'Failed to update location',
          );
        }
      },
    );

    // 🔹 Main location setter logic
    Future<void> setLocation() async {
      try {
        LoggerService.logInfo("🛰 Setting user location...");
        phoneVerification.setUserLocation();
      } catch (e, s) {
        LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'LocationCreationScreen -> setUserLocation',
        );
        ToastNotification.showCustomNotification(
          context,
          isSuccess: false,
          title: "Location Error",
          subTitle: "Could not set your location. Please try again.",
        );
      }
    }

    // 🔹 Handler for requesting location if denied
    Future<void> requestLocationPermission() async {
      LoggerService.logInfo("📍 Requesting location permission...");
      await permissionNotifier.checkPermissions([PermissionType.location]);
      final updatedPermissions = ref.read(permissionCheckerProvider);
      final updatedGranted =
          updatedPermissions[PermissionType.location] ?? false;

      if (!updatedGranted) {
        if (context.mounted) {
          ToastNotification.showCustomNotification(
            context,
            isSuccess: false,
            title: "Permission denied",
            subTitle: "Please enable location to continue.",
          );
          return;
        }
      }
      await setLocation();
    }

    return Scaffold(
      backgroundColor: context.pageBackgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: SizedBox(
          height: context.deviceHeight,
          width: context.deviceWidth,
          child: Stack(
            children: [
              /// 🖼 Background Design
              Column(
                children: [
                  const Expanded(child: SizedBox()),
                  SizedBox(
                    width: double.infinity,
                    child: Image.asset(
                      AppImage.pageBaseDesign,
                      height: context.isSmallDevice ? 180 : 200,
                      fit: BoxFit.fill,
                    ),
                  ),
                ],
              ),

              /// 📍 Foreground content
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 30.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Image.asset(AppImage.worldIcon, height: 59.63.sp),
                      addVerticalSpacing(20),

                      CustomText(
                        text: "Let’s get your location",
                        fontFamily: "Lato",
                        weight: FontWeight.w700,
                        color: context.textWhiteColor,
                        letterSpacing: context.isSmallDevice ? -2 : -2.5,
                        letterHeight: 1.h,
                        size: HelperFunctions.isTabletDevice(context)
                            ? 22.sp
                            : context.isSmallDevice
                                ? 32.sp
                                : 52.sp,
                      ),
                      addVerticalSpacing(15),

                      CustomText(
                        text: "We need it to show you people around you",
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

                      /// 📦 Action Button
                      SwipeButton(
                        width: 200,
                        text: fromPreview
                            ? "Update Location"
                            : (isLocationGranted
                                ? "Set location"
                                : "Enable location"),
                        textSize: 16.sp,
                        textFontWeight: FontWeight.w600,
                        color: context.secondaryColor,
                        textColor: context.violetColor,
                        loading: authViewState.isUpdatingLocation,
                        onClick: () async {
                          if (isLocationGranted) {
                            await setLocation();
                          } else {
                            await requestLocationPermission();
                          }
                        },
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
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/config/route/app_router.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/utils/providers/context_contants.dart';
// import 'package:swipe/core/utils/toast_service.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/modules/authentication/data/state/auth_state.dart';
// import 'package:swipe/modules/authentication/others/onboarding/riverpod/phone_verify.dart';
// import 'package:swipe/modules/authentication/others/shared/riverpod/permissions_checker.dart';
// import 'package:swipe/modules/authentication/view_model/auth_view_model.dart';

// class LocationCreationScreen extends HookConsumerWidget {
//   final bool isFromSocialAuth;
//   const LocationCreationScreen({
//     super.key,
//     this.isFromSocialAuth = false,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final prof = ref.read(phoneVerificationProvider.notifier);

//     useEffect(() {
//       WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) {
//         ref.read(globalBuildContextProvider.notifier).state = context;
//         ref.read(permissionCheckerProvider.notifier).checkPermissions([
//           Permission.location,
//         ]);
//       });
//       return null;
//     }, []);

//     // 🔍 read the current button event state
//     final buttonState = ref.watch(buttonEventsHelperProvider);
//     final fromPreview =
//         buttonState.buttonActionType["locationUpdate"] == "fromPreview";

//     ref.listen<AuthViewState>(
//       authViewModelProvider,
//       (previous, next) {
//         if (next.successMessage != null && !next.isUpdatingLocation) {
//           ToastNotification.showSimpleNotification(
//             title: next.successMessage!,
//           );
//           Get.close(3);
//           if (!fromPreview) {
//             Get.offNamed(
//               Routes.getStartedScreen,
//               arguments: isFromSocialAuth,
//             );
//           }
//         }

//         if (next.errorMessage != null && !next.isUpdatingLocation) {
//           ToastNotification.showCustomNotification(
//             context,
//             isSuccess: false,
//             subTitle: next.errorMessage!,
//             title: 'Error!',
//           );
//         }
//       },
//     );

//     return Scaffold(
//       backgroundColor: context.pageBackgroundColor,
//       resizeToAvoidBottomInset: false,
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
//                   SizedBox(
//                     width: double.infinity,
//                     child: Image.asset(
//                       AppImage.pageBaseDesign,
//                       height: context.isSmallDevice ? 180 : 200,
//                       fit: BoxFit.fill,
//                     ),
//                   )
//                 ],
//               ),
//               Positioned.fill(
//                 child: Container(
//                   padding: EdgeInsets.symmetric(horizontal: 30.w),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Image.asset(
//                         AppImage.worldIcon,
//                         height: 59.63.sp,
//                       ),
//                       addVerticalSpacing(20),
//                       CustomText(
//                         text: "Let’s get your location",
//                         fontFamily: "Lato",
//                         weight: FontWeight.w700,
//                         color: context.textWhiteColor,
//                         letterSpacing: context.isSmallDevice ? -2 : -2.5,
//                         letterHeight: 1.h,
//                         size: HelperFunctions.isTabletDevice(context)
//                             ? 22.sp
//                             : context.isSmallDevice
//                                 ? 32.sp
//                                 : 52.sp,
//                       ),
//                       addVerticalSpacing(15),
//                       CustomText(
//                         text: "We need it to show you people around you",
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

//                       /// 👇 Fixed button logic
//                       SwipeButton(
//                         width: 200,
//                         text: fromPreview ? "Update Location" : "Set location",
//                         textSize: 16.sp,
//                         textFontWeight: FontWeight.w600,
//                         color: context.secondaryColor,
//                         textColor: context.violetColor,
//                         onClick: () {
//                           prof.setUserLocation();
//                         },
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
