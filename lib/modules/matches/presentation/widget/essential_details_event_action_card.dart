import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/modules/home/views/home/widget/home_slider_event.dart';

class EssentialDetailsEventActionCard extends StatelessWidget {
  final Function()? onTapped;
  const EssentialDetailsEventActionCard({
    super.key,
    this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      bottom: 20.h,
      right: 20.w,
      child: HomeSliderEvents(
        svgPath: AppImage.likeIcon,
        size: 44.sp,
        onTapped: onTapped,
      ),
    );
  }
}
