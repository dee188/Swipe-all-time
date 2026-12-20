import 'package:flutter/material.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/helper_functions.dart';

import 'custom_text.dart';

class AppBarTitleText extends StatelessWidget {
  final String label;
  const AppBarTitleText({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return CustomText(
      text: label,
      size: HelperFunctions.isTabletDevice(context) ? 12 : 16,
      weight: FontWeight.w700,
      color: context.blackColor,
      fontFamily: "Lato",
    );
  }
}
