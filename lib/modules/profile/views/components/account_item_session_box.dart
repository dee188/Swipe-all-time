import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/config/theme/app_theme.dart';

class AccountItemSessionBox extends StatelessWidget {
  final List<Widget> children;
  final double? height;
  final Color? backgroundColor;
  final EdgeInsets? boxPadding;
  const AccountItemSessionBox({
    super.key,
    required this.children,
    this.height,
    this.backgroundColor,
    this.boxPadding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: boxPadding ??
          EdgeInsets.symmetric(
            horizontal: 20.w,
            vertical: 15.h,
          ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.r),
        color: backgroundColor ?? context.whiteColor,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      ),
    );
  }
}
