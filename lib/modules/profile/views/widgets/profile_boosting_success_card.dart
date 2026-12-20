import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

class SuccessProfileBoostingBottomSheetBox extends StatelessWidget {
  const SuccessProfileBoostingBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _AvatarRow(),
        addVerticalSpacing(AppSpacing.medium),
        CustomText(
          text: "Hurray your profile is 3x reachable.",
          size: 38.h,
          weight: FontWeight.w700,
          isCenter: true,
          color: context.blackColor,
          letterHeight: 1,
          letterSpacing: -2,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(AppSpacing.small),
        CustomText(
          text:
              "You now have more visibility. Your profile has been upgraded to x3 top profile.",
          size: 16,
          isCenter: true,
          color: context.textGreyColor,
          letterHeight: 1.2,
          letterSpacing: .2,
          fontFamily: "Lato",
        ),
      ],
    );
  }
}

class _AvatarRow extends StatelessWidget {
  const _AvatarRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ThemedImage(
          lightImage: AppImage.avatarOnePremium,
          darkImage: AppImage.avatarOneBlackPremium,
          height: 60.h,
        ),
        addHorizontalSpacing(AppSpacing.medium),
        ThemedImage(
          lightImage: AppImage.avatarTwoPremium,
          darkImage: AppImage.avatarTwoBlackPremium,
          height: 60.h,
        ),
        addHorizontalSpacing(AppSpacing.medium),
        ThemedImage(
          lightImage: AppImage.avatarThreeBooster,
          darkImage: AppImage.avatarThreeDarkBooster,
          height: 70.h,
        ),
      ],
    );
  }
}
