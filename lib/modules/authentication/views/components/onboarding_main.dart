import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../domain/view_model/notifier/text_controllers.dart';

class OnboardingMain extends HookConsumerWidget {
  const OnboardingMain({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      Future.microtask(() {
        ref.read(textControllersProvider.notifier).initializeStartups();
      });
      return null;
    }, const []);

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
              _buildBackground(context),
              _buildContent(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackground(BuildContext context) {
    return Column(
      children: [
        const Spacer(),
        SizedBox(
          width: double.infinity,
          child: Image.asset(
            AppImage.pageBaseDesign,
            height: context.isSmallDevice ? 180 : null,
            fit: context.isSmallDevice ? BoxFit.fill : null,
          ),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext context, WidgetRef ref) {
    return Positioned.fill(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildHeader(context),
          _buildFooter(context),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        addVerticalSpacing(60.sp),
        CustomText(
          text: "More Than\njust a Match!",
          fontFamily: "Poppins",
          weight: FontWeight.w600,
          isCenter: true,
          color: context.textWhiteColor,
          letterSpacing: context.isSmallDevice ? -2 : -4,
          letterHeight: 1.1,
          size: context.isSmallDevice ? 32 : 52,
        ),
        addVerticalSpacing(50),
        Image.asset(
          AppImage.onboardingCenterImages,
          height: context.isSmallDevice ? 170 : 256.sp,
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        SwipeButton(
          width: 200,
          text: "Sign up",
          color: context.primaryColor,
          onClick: () => Get.toNamed(Routes.onboardingAuthMethodScreen),
        ),
        addVerticalSpacing(10),
        CustomTextButton(
          text: "Sign in",
          onClick: () => Get.toNamed(Routes.loginMainScreen),
        ),
        addVerticalSpacing(context.isSmallDevice ? 25 : 50),
      ],
    ).paddingSymmetric(horizontal: 20);
  }
}

///
///
///
// class OnboardingMain extends HookConsumerWidget {
//   const OnboardingMain({super.key});
//
//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     ref.read(initiateAuthCall);
//     useEffect(() {
//       WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) {
//         ref
//             .read(
//           textControllersProvider.notifier,
//         )
//             .initializeTextController([
//           TextControllerStrings.phoneNumber,
//           TextControllerStrings.password,
//           TextControllerStrings.confirmPassword,
//         ]);
//       });
//       return null;
//     }, []);
//     return Scaffold(
//       backgroundColor: context.pageBackgroundColor,
//       resizeToAvoidBottomInset: false,
//       body: SafeArea(
//         bottom: false,
//         child: SizedBox(
//           height: context.deviceHeight,
//           width: context.deviceWidth,
//           child: Stack(children: [
//             Column(children: [
//               Spacer(),
//               SizedBox(
//                 width: double.infinity,
//                 child: Image.asset(
//                   AppImage.pageBaseDesign,
//                   height: context.isSmallDevice ? 180 : null,
//                   fit: context.isSmallDevice ? BoxFit.fill : null,
//                   // width: double.infinity,
//                 ),
//               )
//             ]),
//             Positioned.fill(
//               child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
//                 Column(children: [
//                   addVerticalSpacing(60.sp),
//                   CustomText(
//                     text: "More Than\njust a Match!",
//                     fontFamily: "Poppins",
//                     weight: FontWeight.w600,
//                     isCenter: true,
//                     color: context.textWhiteColor,
//                     letterSpacing: context.isSmallDevice ? -2 : -4,
//                     letterHeight: 1.1,
//                     size: context.isSmallDevice ? 32 : 52,
//                   ),
//                   addVerticalSpacing(50),
//                   Image.asset(
//                     AppImage.onboardingCenterImages,
//                     height: context.isSmallDevice ? 170 : 256.sp,
//                     // height: 256,
//                   )
//                 ]),
//                 Column(mainAxisAlignment: MainAxisAlignment.end, children: [
//                   SwipeButton(
//                     width: 200,
//                     text: "Sign up",
//                     color: context.primaryColor,
//                     onClick: () {
//                       Get.toNamed(
//                         Routes.onboardingAuthMethodScreen,
//                       );
//                     },
//                   ),
//                   addVerticalSpacing(10),
//                   CustomTextButton(
//                     text: "Sign in",
//                     onClick: () {
//                       Get.toNamed(
//                         Routes.loginMainScreen,
//                       );
//                     },
//                   ),
//                   addVerticalSpacing(context.isSmallDevice ? 25 : 50),
//                 ]).paddingSymmetric(
//                   horizontal: 20,
//                 ),
//               ]),
//             )
//           ]),
//         ),
//       ),
//     );
//   }
// }
