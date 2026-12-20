import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

class HomeSliderEvents extends StatelessWidget {
  final String svgPath;
  final Function()? onTapped;
  final double size;
  const HomeSliderEvents({
    super.key,
    required this.svgPath,
    this.onTapped,
    this.size = 37.93,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        height: size,
        width: size,
        padding: EdgeInsets.all(size * 0.1318),
        decoration: BoxDecoration(
          color: HexColor("#FFFFFF").withValues(alpha: 0.49),
          border: Border.all(
            color: HexColor("#FFFFFF").withValues(alpha: .297),
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(100),
          boxShadow: [
            BoxShadow(
              color: HexColor("#000000").withValues(alpha: .15),
              offset: Offset(0, 1.08),
              blurRadius: 2.r,
              spreadRadius: 0,
            ),
          ],
        ),
        child: SvgPicture.asset(
          svgPath,
        ),
      ),
    );
  }
}
