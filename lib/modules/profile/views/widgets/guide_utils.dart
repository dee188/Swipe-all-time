import 'package:flutter/material.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

class GuideHeaderText extends StatelessWidget {
  final String label;
  final double? size;
  final FontWeight? weight;
  const GuideHeaderText({
    super.key,
    this.weight,
    this.size,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return CustomText(
      text: label,
      color: context.blackColor,
      letterSpacing: 0.5,
      size: size ?? 14,
      weight: weight ?? FontWeight.w600,
      fontFamily: "Sanchez",
    );
  }
}

class NumberingTextBox extends StatelessWidget {
  final int? index;
  final String text;
  final bool hideIndex;
  const NumberingTextBox({
    super.key,
    this.index,
    this.hideIndex = false,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (!hideIndex) ...[
        CustomText(
          text: index != null ? "$index." : "•",
          color: context.blackColor,
          letterSpacing: -.2,
          letterHeight: 1.3,
          fontFamily: "Sanchez",
        ),
        if (index != null)
          addHorizontalSpacing(index! > 9 ? 5 : 10)
        else
          addHorizontalSpacing(5),
      ],
      Expanded(
        child: CustomText(
          text: text,
          color: context.blackColor,
          letterSpacing: 0,
          letterHeight: 1.34,
          fontFamily: "Sanchez",
        ),
      ),
    ]);
  }
}
