import 'package:flutter/material.dart';
import '../../config/theme/app_theme.dart';
import '../utils/constants/constants.dart' show Constants;
import 'spacer.dart' show AppSpacing;

class CustomDefaultCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? margin, padding;
  final double? width, height;
  final Color? bgColor;
  final bool noBorder;
  const CustomDefaultCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.bgColor,
    this.noBorder = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      padding: padding ??
          EdgeInsets.symmetric(
            horizontal: 22,
            vertical: 26,
          ),
      margin: margin ??
          EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding,
            vertical: AppSpacing.large,
          ),
      decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: noBorder
              ? null
              : Border.all(
                  width: 1,
                  color: context.borderColor,
                )),
      child: child,
    );
  }
}
