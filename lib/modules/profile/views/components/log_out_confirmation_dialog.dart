import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';

class LogoutConfirmationBottomSheetBox extends ConsumerWidget {
  const LogoutConfirmationBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Color itemColor = context.isDarkMode
        ? ThemeColors.redDarkColor
        : ThemeColors.redLightColor;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 26.r,
          backgroundColor: itemColor.withValues(alpha: .2),
          child: SvgPicture.asset(
            AppImage.logoutIcon,
            colorFilter: ColorFilter.mode(
              itemColor,
              BlendMode.srcIn,
            ),
          ),
        ),
        addVerticalSpacing(10),
        CustomText(
          text: "Are you sure you want to logout?",
          color: context.blackColor,
          fontFamily: "Lato",
          weight: FontWeight.w700,
          isCenter: true,
          letterSpacing: -.5,
          size: 24.sp,
        ),
        CustomText(
          text: "Note th at your current session would be ended.",
          color: context.textGreyColor,
          fontFamily: "Lato",
          isCenter: true,
          letterSpacing: -.5,
          size: 16.sp,
        ),
        addVerticalSpacing(AppSpacing.xLarge),
        SwipeButton(
          width: 200,
          text: "Yes",
          textSize: 16.sp,
          textColor: context.buttonTextColor,
          onClick: () {
            ref.read(phoneVerificationProvider.notifier).logout();
          },
        ),
        addVerticalSpacing(25),
        CustomTextButton(
          text: "No",
          textSize: 16.sp,
          weight: FontWeight.w600,
          color: context.blackColor,
          onClick: () {
            Get.back();
          },
        ),
        addVerticalSpacing(AppSpacing.medium),
      ],
    );
  }
}
