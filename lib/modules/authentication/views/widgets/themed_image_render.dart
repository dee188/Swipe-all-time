import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ThemedImage extends StatelessWidget {
  final String lightImage;
  final String darkImage;
  final double height;
  final Function()? onTapped;

  const ThemedImage({
    super.key,
    required this.lightImage,
    required this.darkImage,
    required this.height,
    this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.isDarkMode;
    return GestureDetector(
      onTap: onTapped,
      child: lightImage.endsWith(".svg")
          ? SvgPicture.asset(
              isDarkMode ? darkImage : lightImage,
              height: height,
            )
          : Image.asset(
              isDarkMode ? darkImage : lightImage,
              height: height,
            ),
    );
  }
}

class IconBuilder extends StatelessWidget {
  final String iconPath;
  final double size;
  final Color? color;
  final bool noColor;
  final VoidCallback? onTapped;
  const IconBuilder({
    super.key,
    required this.iconPath,
    this.size = 40,
    this.noColor = false,
    this.color,
    this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    bool isSvg = iconPath.endsWith(".svg");
    return Skeleton.shade(
      child: GestureDetector(
        onTap: onTapped,
        child: isSvg
            ? SvgPicture.asset(
                iconPath,
                colorFilter: noColor
                    ? null
                    : ColorFilter.mode(
                        color ?? Colors.transparent,
                        BlendMode.srcIn,
                      ),
                height: size.sp,
              )
            : Image.asset(
                iconPath,
                height: size,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}
