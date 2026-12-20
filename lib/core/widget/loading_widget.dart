import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LoadingWidget extends StatelessWidget {
  final Color? color;
  final double? changeHeight;
  final double? changeWidth;

  const LoadingWidget({
    super.key,
    this.color = Colors.white,
    this.changeHeight,
    this.changeWidth,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: changeWidth ?? 35.w,
      height: changeHeight ?? 35.h,
      child: Center(
        child: Platform.isIOS
            ? CupertinoActivityIndicator(
                radius: 10.r,
                color: color,
              )
            : CircularProgressIndicator(
                color: color,
                strokeWidth: 3.w,
                backgroundColor: Colors.grey,
              ),
      ),
    );
  }
}

class LoadingDialog extends StatelessWidget {
  final Color? color;

  const LoadingDialog({
    super.key,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Center(
        child: LoadingWidget(color: color),
      ),
    );
  }
}
