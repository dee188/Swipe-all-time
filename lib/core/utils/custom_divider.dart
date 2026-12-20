import 'package:flutter/material.dart';

class CustomDivider extends StatelessWidget {
  final double height;
  final double thickness;
  final Color? color;

  const CustomDivider({
    super.key,
    this.height = 0.0,
    this.thickness = 0.89,
    this.color, // Default color
  });

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      thickness: thickness,
      color: color ?? const Color(0xFFBFCFE3).withValues(alpha: .35),
    );
  }
}
