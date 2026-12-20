import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/core/utils/app_colors.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class PaymentSuccessWidget extends StatelessWidget {
  final VoidCallback? onDone;
  const PaymentSuccessWidget({super.key, this.onDone});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          addVerticalSpacing(AppSpacing.xxLarge),
          Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.green,
            size: 80.r,
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomText(
            text: "Payment Successful!",
            size: 24.sp,
            weight: FontWeight.w700,
            color: context.isDarkMode ? ThemeColors.darkIconBoxColor : null,
          ),
          addVerticalSpacing(AppSpacing.small),
          CustomText(
            text: "Your transaction has been completed successfully.",
            size: 16.sp,
            isCenter: true,
            color: context.isDarkMode ? Colors.grey[400] : Colors.grey[600],
          ),
          addVerticalSpacing(AppSpacing.xxLarge),
          SwipeButton(
            text: "Done",
            width: double.infinity,
            onClick: () {
              if (onDone != null) {
                onDone!();
              } else {
                Get.back();
              }
            },
          ),
          addVerticalSpacing(AppSpacing.medium),
        ],
      ),
    );
  }
}
