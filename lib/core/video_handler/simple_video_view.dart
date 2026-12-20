import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';

class VideoPlayerScreen extends HookConsumerWidget {
  const VideoPlayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      Future.microtask(() {
        final authVM = ref.read(authViewModelProvider.notifier);
        authVM.sysAuth(); // make sure this is async & non-blocking
      });
      return null;
    }, []);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          /// Background
          Image.asset(
            AppImage.onboardingBg1,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),

          /// Foreground content
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
              ),
              child: Column(
                children: [
                  /// Title text at top
                  Padding(
                    padding: EdgeInsets.only(top: 60.h),
                    child: IgnorePointer(
                      child: CustomText(
                        text: "More Than \n just a Match!",
                        size: 36.sp, // slightly smaller for iPad scaling
                        isCenter: true,
                        letterSpacing: -1,
                        letterHeight: 1.2.h,
                        color: Colors.white,
                        weight: FontWeight.w500,
                        fontFamily: 'Lato',
                      ),
                    ),
                  ),

                  const Spacer(),

                  /// Buttons at bottom
                  SwipeButton(
                    width: double.infinity,
                    text: "Sign up",
                    color: context.primaryColor,
                    textColor: context.whiteColor,
                    onClick: () {
                      Get.toNamed(Routes.onboardingAuthMethodScreen);
                    },
                  ),
                  addVerticalSpacing(AppSpacing.xSmall),
                  SwipeButton(
                    text: "Sign in",
                    textSize: 16.sp,
                    width: double.infinity,
                    textColor: context.primaryColor,
                    color: context.secondaryColor,
                    onClick: () {
                      Get.toNamed(Routes.loginMainScreen);
                    },
                  ),

                  SizedBox(height: 20.h), // bottom spacing
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
