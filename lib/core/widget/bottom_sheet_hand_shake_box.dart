import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../config/theme/app_theme.dart';
import '../utils/core_utils_exporter.dart';
import 'core_widget_exporter.dart';
import 'spacer.dart';

class BottomSheetHandShakeBox extends StatelessWidget {
  final String label, description;
  final String? buttonText;
  final Function()? onTapped;
  const BottomSheetHandShakeBox({
    super.key,
    required this.label,
    required this.description,
    this.buttonText,
    this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppImage.handShake,
          width: context.isSmallDevice ? 120.w : 160.w,
        ),
        addVerticalSpacing(5),
        SizedBox(
          width: 290.w,
          child: CustomText(
            text: label,
            size: HelperFunctions.isTabletDevice(context)
                ? 16.sp
                : context.isSmallDevice
                    ? 22.sp
                    : 24.sp,
            fontFamily: "Lato",
            letterSpacing: -1.3,
            letterHeight: 1.1,
            isCenter: true,
            weight: FontWeight.w500,
            color: context.blackColor,
          ),
        ),
        addVerticalSpacing(5),
        SizedBox(
          width: 320.w,
          child: CustomText(
            text: description,
            size: HelperFunctions.isTabletDevice(context)
                ? 12.sp
                : context.isSmallDevice
                    ? 15.sp
                    : 17.sp,
            fontFamily: "Lato",
            letterSpacing: -1,
            letterHeight: 1,
            isCenter: true,
            color: context.ashColor,
          ),
        ),
        addVerticalSpacing(30),
        if (onTapped != null)
          SwipeButton(
            width: 200,
            text: buttonText ?? "",
            textFontWeight: FontWeight.w600,
            textColor: context.whiteColor,
            onClick: onTapped,
          ),
      ],
    );
  }
}
