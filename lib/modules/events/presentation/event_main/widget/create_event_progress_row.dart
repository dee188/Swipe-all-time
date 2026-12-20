import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class CreateEventProgressRow extends StatelessWidget {
  final int activeIndex;
  const CreateEventProgressRow({
    super.key,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    Color itemColor = HexColor("#E3E7EA");
    return Column(
      children: [
        Row(
          children: [
            _ItemBall(
              activeIndex >= 1,
            ),
            Expanded(
              child: CustomDivider(
                color: activeIndex >= 1 ? context.secondaryColor : itemColor,
                thickness: 1.5,
              ),
            ),
            _ItemBall(
              activeIndex == 2,
            ),
            Expanded(
              child: CustomDivider(
                color: activeIndex == 2 ? context.secondaryColor : itemColor,
                thickness: 1.5,
              ),
            ),
            _ItemBall(
              activeIndex == 3,
            ),
          ],
        ).paddingSymmetric(
          horizontal: AppSpacing.medium,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            CustomText(
              text: "Event Basics",
              size: 10.sp,
              color: context.blackColor,
              fontFamily: "Lato",
            ),
            CustomText(
              text: "Event Details",
              size: 10.sp,
              color: context.blackColor,
              fontFamily: "Lato",
            ),
            CustomText(
              text: "Preview",
              size: 10.sp,
              color: context.blackColor,
              fontFamily: "Lato",
            ).paddingOnly(right: 10.w),
          ],
        )
      ],
    );
  }
}

class _ItemBall extends StatelessWidget {
  final bool isPassed;
  const _ItemBall(this.isPassed);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 24.h,
      width: 24.w,
      decoration: BoxDecoration(
        color: isPassed ? context.secondaryColor : Colors.transparent,
        shape: BoxShape.circle,
        border: Border.all(
          width: 1.5.w,
          color: isPassed ? context.secondaryColor : HexColor("#E3E7EA"),
        ),
      ),
    );
  }
}
