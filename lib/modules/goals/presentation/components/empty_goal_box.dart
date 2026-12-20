import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';

class EmptyGoalBox extends ConsumerWidget {
  const EmptyGoalBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(goalsViewModelProvider.notifier);
    Future<void> refreshView() async {
      Future.microtask(() {
        notifier.fetchGoals();
      });
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconBuilder(
            iconPath: AppImage.goalBookIcon,
            size: 75.sp,
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomText(
            text: "No goals added",
            size: 16.sp,
            weight: FontWeight.w600,
          ),
          addVerticalSpacing(AppSpacing.medium),
          SizedBox(
            width: 1.sw * .75,
            child: CustomText(
              text:
                  "Setting goals is a personal process—what works for one person may not work for another. Experiment, explore, and find what feels right for you.",
              size: 13.sp,
              isCenter: true,
              color: context.textGreyColor,
            ),
          ),
          addVerticalSpacing(AppSpacing.large),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SwipeButton(
                width: 221,
                text: "Add goal",
                onClick: () {
                  Get.toNamed(Routes.createGoalScreen);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class EmptyGoalState extends StatelessWidget {
  final VoidCallback? onRefresh;
  final bool showRefreshButton;

  const EmptyGoalState({
    super.key,
    this.onRefresh,
    this.showRefreshButton = true,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconBuilder(iconPath: AppImage.goalBookIcon, size: 75.sp),
          addVerticalSpacing(12),
          CustomText(
            text: "No Goal Found",
            color: context.textGreyColor,
            size: HelperFunctions.isTabletDevice(context) ? 16.sp : 20.sp,
            fontFamily: "Lato",
            weight: FontWeight.w600,
          ),
          addVerticalSpacing(8),
          CustomText(
            text: showRefreshButton
                ? "Start by creating a new goal or try refreshing."
                : "Try adjusting your search query.",
            color: context.ashColor,
            size: HelperFunctions.isTabletDevice(context) ? 12.sp : 14.sp,
            fontFamily: "Lato",
            weight: FontWeight.w400,
          ),
          if (showRefreshButton) ...[
            addVerticalSpacing(20),
            PillButton(
              label: "Refresh",
              onTap: onRefresh!,
            ),
          ],
        ],
      ),
    );
  }
}

class PillButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const PillButton({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(28.r),
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 5.h),
        decoration: BoxDecoration(
          border: Border.all(
            color: HexColor('#BC16F6'),
            width: 1.w,
          ),
          borderRadius: BorderRadius.circular(28.r),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: HexColor('#BC16F6'),
            fontWeight: FontWeight.w600,
            fontFamily: 'Lato',
            fontSize: 14.sp,
          ),
        ),
      ),
    );
  }
}
