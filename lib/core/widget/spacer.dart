import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

Widget addVerticalSpacing(double h) {
  return SizedBox(
    height: h,
  );
}

Widget addHorizontalSpacing(double w) {
  return SizedBox(
    width: w,
  );
}

class AppSpacing {
  static double xSmall = 4.0.sp;
  static double small = 8.0.sp;
  static double medium = 16.0.sp;
  static double large = 24.0.sp;
  static double xLarge = 40.0.sp;
  static double xxLarge = 70.0.sp;
}
