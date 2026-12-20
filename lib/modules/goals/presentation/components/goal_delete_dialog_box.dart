import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/swipe_button.dart';
import 'package:swipe/modules/goals/domain/view_model/goals_provider.dart';

class GoalDeleteDialogBox extends ConsumerWidget {
  final String goalId;
  const GoalDeleteDialogBox({super.key, required this.goalId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.read(goalsProvider.notifier);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: context.deviceWidth * .1),
      padding: EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.large,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: context.whiteColor,
      ),
      child: Column(
        children: [
          SizedBox(
            width: 200.w,
            child: CustomText(
              text: "Are you sure, you want to delete this goal?",
              isCenter: true,
              weight: FontWeight.w700,
            ),
          ),
          addVerticalSpacing(AppSpacing.large),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SwipeButton(
                width: 120,
                height: 35,
                text: "Confirm",
                radius: 8,
                color: ThemeColors.greenColor,
                textColor: ThemeColors.textWhiteColor,
                onClick: () {
                  Get.close(1);
                  provider.deleteGoal(goalId);
                },
              ),
              SwipeButton(
                width: 120,
                height: 35,
                text: "Cancel",
                radius: 8,
                color: ThemeColors.redColor,
                textColor: ThemeColors.textWhiteColor,
                onClick: () {
                  Get.close(1);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
