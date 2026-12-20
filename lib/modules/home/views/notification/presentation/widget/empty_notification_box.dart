import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class EmptyNotificationBox extends StatelessWidget {
  const EmptyNotificationBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 50.r,
          backgroundColor: HexColor("#E0E0F4"),
          child: SvgPicture.asset(
            AppImage.notificationIcon,
            height: HelperFunctions.isTabletDevice(context) ? 30.sp : 50.sp,
          ),
        ),
        addVerticalSpacing(AppSpacing.medium),
        CustomText(
          text: "No notification",
          weight: FontWeight.w700,
          color: context.blackColor,
          size: HelperFunctions.isTabletDevice(context) ? 18.sp : 20.sp,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(AppSpacing.small),
        SizedBox(
          width: 1.sw * .6,
          child: CustomText(
            text: "When someone likes your profile, you will see them here ",
            weight: FontWeight.w700,
            color: context.ashColor,
            size: HelperFunctions.isTabletDevice(context) ? 11.sp : 12.sp,
            isCenter: true,
            letterHeight: 0,
            fontFamily: "Lato",
          ),
        ),
      ],
    );
  }
}
