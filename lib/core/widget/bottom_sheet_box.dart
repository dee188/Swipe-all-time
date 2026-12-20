import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';

Future<void> showSwipeBottomSheet(
  BuildContext context, {
  required Widget child,
  Widget? topLeftChild,
  double? height,
  Color? bgColor,
  bool showCloseIcon = false,
  bool canDismiss = false,
  bool? isScrollControlled,
}) async {
  Get.bottomSheet(
    SafeArea(
      bottom: false,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
        padding: MediaQuery.of(context).viewInsets, // 👈 responds to keyboard
        child: Container(
          width: 1.sw,
          constraints: BoxConstraints(
            maxHeight: height ?? MediaQuery.of(context).size.height * .8,
          ),
          decoration: BoxDecoration(
            color: bgColor ?? context.backgroundColor,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(25),
              topRight: Radius.circular(25),
            ),
          ),
          padding: bgColor != null ? null : EdgeInsets.all(20.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (showCloseIcon)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    topLeftChild ?? const SizedBox.shrink(),
                    GestureDetector(
                      onTap: () => Get.back(),
                      child: CircleAvatar(
                        radius: HelperFunctions.getItemSize(16, 4),
                        backgroundColor: context.greyColor,
                        child: Icon(
                          Icons.close,
                          size: 14.sp,
                          color: context.blackColor,
                        ),
                      ),
                    ),
                  ],
                ),
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    elevation: 0,
    ignoreSafeArea: true,
    isDismissible: !showCloseIcon && canDismiss,
    isScrollControlled: isScrollControlled ?? true, // 👈 ensure scroll control
    enableDrag: false,
    enterBottomSheetDuration: const Duration(milliseconds: 340),
    exitBottomSheetDuration: const Duration(milliseconds: 340),
  );
}
