import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class AuthMethodButton extends StatelessWidget {
  final String svgPath, label;
  final double iconSize;
  final Color? borderColor;
  final Color? textColor;
  final Color? svgColor;
  final Function()? onTapped;
  final bool isLoading;

  const AuthMethodButton({
    super.key,
    required this.svgPath,
    required this.label,
    this.onTapped,
    required this.iconSize,
    this.borderColor,
    this.textColor,
    this.svgColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SwipeButton(
      width: 200,
      text: "",
      outline: true,
      color: borderColor ?? context.textWhiteColor,
      onClick: isLoading ? null : onTapped,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (isLoading) ...[
            SizedBox(
              height: 18.h,
              width: 18.w,
              child: CircularProgressIndicator(
                strokeWidth: 2.w,
                valueColor: AlwaysStoppedAnimation<Color>(
                  textColor ?? context.textWhiteColor,
                ),
              ),
            ),
          ] else ...[
            SvgPicture.asset(
              svgPath,
              height: HelperFunctions.getItemSize(
                iconSize,
                5.h,
              ),
              colorFilter: svgColor != null
                  ? ColorFilter.mode(svgColor!, BlendMode.srcIn)
                  : null,
            ),
            addHorizontalSpacing(15),
            CustomText(
              text: label,
              color: textColor ?? context.textWhiteColor,
              size: HelperFunctions.isTabletDevice(context)
                  ? 11.sp
                  : Constants.buttonTextSize,
              weight: FontWeight.w600,
            ),
          ],
        ],
      ),
    );
  }
}
