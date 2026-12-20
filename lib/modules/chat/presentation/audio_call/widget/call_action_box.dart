import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

class CallActionBox extends StatelessWidget {
  final String svgPath;
  final double? radius, iconSize;
  final Color? color, iconColor;
  final Function()? onTapped;
  const CallActionBox({
    super.key,
    required this.svgPath,
    this.color,
    this.iconSize,
    this.iconColor,
    this.radius,
    this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: CircleAvatar(
        radius: (radius ?? 22).sp,
        backgroundColor: color ?? Colors.white,
        child: IconBuilder(
          iconPath: svgPath,
          color: iconColor,
          size: (iconSize ?? 24).sp,
        ),
      ),
    );
  }
}
