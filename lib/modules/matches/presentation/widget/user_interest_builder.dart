import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class UserInterestsBuilder extends ConsumerWidget {
  final List<String> userInterests;
  const UserInterestsBuilder({
    super.key,
    required this.userInterests,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Interests",
          color: context.textBlackColor,
          weight: FontWeight.w600,
          fontFamily: "Lato",
          size: HelperFunctions.isTabletDevice(context) ? 12 : 18,
        ),
        addVerticalSpacing(AppSpacing.small),
        CustomDefaultCard(
          noBorder: true,
          margin: EdgeInsets.zero,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.small,
            vertical: AppSpacing.medium,
          ),
          bgColor: context.whiteColor.withValues(alpha: .1),
          child: Wrap(
            runSpacing: AppSpacing.medium,
            spacing: AppSpacing.medium,
            children: List.generate(
              userInterests.length,
              (index) {
                String interest = userInterests[index];
                return InterestMainItemBox(
                  label: interest,
                );
              },
            ).toList(),
          ),
        ),
      ],
    );
  }
}

class InterestMainItemBox extends StatelessWidget {
  final String label;

  const InterestMainItemBox({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 35.h,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: AppSpacing.small,
          ),
          decoration: BoxDecoration(
            color: context.whiteColor,
            borderRadius: BorderRadius.circular(45.r),
            border: Border.all(
              width: 1.w,
              color: context.border2Color.withValues(alpha: .2),
            ),
          ),
          child: CustomText(
            text: label,
            fontFamily: "Lato",
            weight: FontWeight.w500,
            size: HelperFunctions.isTabletDevice(context) ? 16.sp : 12.sp,
          ),
        ),
      ],
    );
  }
}
