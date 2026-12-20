import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/core/utils/helper_functions.dart';

import '../../config/theme/app_theme.dart';
import '../utils/assets_managment.dart';
import 'core_widget_exporter.dart';
import 'spacer.dart';

class BottomSheetLoaderBox extends StatelessWidget {
  final String label, description;
  const BottomSheetLoaderBox({
    super.key,
    required this.label,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        addVerticalSpacing(AppSpacing.large),
        RotatingImageLoader(
          imagePath: AppImage.loader,
          size: 65,
        ),
        addVerticalSpacing(AppSpacing.medium),
        CustomText(
          text: label,
          size: HelperFunctions.isTabletDevice(context) ? 18 : 24,
          fontFamily: "Lato",
          weight: FontWeight.w500,
          color: context.blackColor,
        ),
        addVerticalSpacing(AppSpacing.small),
        CustomText(
          text: description,
          size: HelperFunctions.isTabletDevice(context) ? 16 : 18,
          fontFamily: "Lato",
          letterSpacing: -1,
          letterHeight: 1,
          isCenter: true,
          color: context.ashColor,
        ),
        addVerticalSpacing(1.sh * .1),
      ],
    );
  }
}
