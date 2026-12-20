import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/model/plans_model_res.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';

class PremiumPlansBuilder extends HookConsumerWidget {
  const PremiumPlansBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);

    final plans = state.plansModelRes?.data ?? [];
    if (plans.isEmpty) {
      return const Positioned(
        top: 180,
        left: 0,
        right: 0,
        child: Center(
          child: CustomText(
            text: "No premium plans available",
          ),
        ),
      );
    }

    return Positioned(
      top: 180,
      left: 0,
      right: 0,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            height: 1.sh * .11.h,
            width: 1.sw * .75,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: context.borderColor,
                width: .5.w,
              ),
              color: context.whiteColor,
            ),
            child: Row(
              children: plans.map((plan) {
                return PlanTypeBox(plan: plan);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class PlanTypeBox extends ConsumerWidget {
  final PlansData plan;
  const PlanTypeBox({super.key, required this.plan});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountInfoState = ref.watch(accountSettingsProvider);

    bool isSelected = accountInfoState.selectedPremiumPlan?.id == plan.id;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(accountSettingsProvider.notifier).updateSelectedPlan(
                pickedPlan: plan,
              );
        },
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.only(
              topLeft: plan.duration?.contains("2") == true
                  ? const Radius.circular(8)
                  : Radius.zero,
              topRight: plan.duration?.contains("3") == true
                  ? const Radius.circular(8)
                  : Radius.zero,
              bottomLeft: plan.duration?.contains("2") == true
                  ? const Radius.circular(8)
                  : Radius.zero,
              bottomRight: plan.duration?.contains("3") == true
                  ? const Radius.circular(8)
                  : Radius.zero,
            ),
            color: isSelected
                ? context.isDarkMode
                    ? context.secondaryColor
                    : context.primaryColor
                : Colors.transparent,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (plan.recommended == true) ...[
                Container(
                  height: 21,
                  width: 86,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    color: isSelected
                        ? context.whiteColor
                        : context.secondaryColor,
                  ),
                  child: CustomText(
                    text: "Recommended",
                    size: 8.sp,
                    color:
                        isSelected ? context.blackColor : context.violetColor,
                  ),
                ),
                addVerticalSpacing(5),
              ],
              CustomText(
                text: plan.duration ?? "",
                color: isSelected ? context.whiteColor : context.blackColor,
              ),
              addVerticalSpacing(AppSpacing.small),
              CustomText(
                text: plan.price ?? "",
                size: 20.sp,
                color: isSelected ? context.whiteColor : context.blackColor,
                weight: FontWeight.w700,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FeatureBox extends StatelessWidget {
  final String label;
  const FeatureBox({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 53.h,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          SvgPicture.asset(AppImage.markCheckIcon),
          addHorizontalSpacing(AppSpacing.small),
          Expanded(
            child: CustomText(
              text: label,
              size: 18.sp,
              letterSpacing: -.5,
              color: context.blackColor,
            ),
          ),
        ],
      ),
    );
  }
}
