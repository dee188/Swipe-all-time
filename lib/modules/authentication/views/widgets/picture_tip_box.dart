import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class PictureUploadTipSheetBox extends StatelessWidget {
  const PictureUploadTipSheetBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Photo advice",
          weight: FontWeight.w700,
          size: 24.sp,
          fontFamily: "Lato",
        ),
        CustomText(
          text:
              "Ensure that the age is correct. Let’s keep this community authentic.",
          color: context.ashColor,
          letterSpacing: -1.2,
          letterHeight: 1.3,
          size: 16,
        ),
        addVerticalSpacing(20),
        CheckTipItemBox(
          label: "Flash a smile",
        ),
        addVerticalSpacing(10),
        CheckTipItemBox(
          label: "Make sure it’s just you",
        ),
        addVerticalSpacing(10),
        CheckTipItemBox(
          label: "Don’t use a blurry picture",
        ),
      ],
    );
  }
}

class CheckTipItemBox extends StatelessWidget {
  final String label;
  const CheckTipItemBox({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SvgPicture.asset(
          AppImage.tipCheck,
          height: 20.sp,
        ),
        addHorizontalSpacing(8),
        CustomText(
          text: label,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 10.sp : 16.sp,
        ),
      ],
    );
  }
}
