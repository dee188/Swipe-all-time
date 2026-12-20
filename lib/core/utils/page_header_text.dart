import 'package:flutter/material.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/custom_text.dart';

class PageHeaderText extends StatelessWidget {
  final String label;
  const PageHeaderText({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return CustomText(
      text: label,
      fontFamily: "Lato",
      weight: FontWeight.w700,
      letterSpacing: -1,
      color: context.blackColor,
      size: 38,
    );
  }
}
