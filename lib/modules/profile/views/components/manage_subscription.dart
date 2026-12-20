import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/views/subscription/riverpod/subscription_provider.dart';

class ManageSubscriptionView extends ConsumerWidget {
  const ManageSubscriptionView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: SizedBox(
            height: 24.h,
            width: 24.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          addVerticalSpacing(AppSpacing.medium),
          PageHeaderText(
            label: "Manage subscription",
          ),
          addVerticalSpacing(AppSpacing.small),
          CustomText(
            text: "Upgrade, change or cancel your plan here.",
            size: 17,
            color: context.textGreyColor,
            weight: FontWeight.w600,
          ),
          addVerticalSpacing(AppSpacing.medium),
          _PlanInfoBuilder(),
          addVerticalSpacing(20),
          _FreePlanInfoBuilder(),
          addVerticalSpacing(AppSpacing.small),
          CustomDivider(),
          addVerticalSpacing(AppSpacing.xxLarge),
          SwipeButton(
            width: 200,
            text: "Change plan",
            textColor: context.buttonTextColor,
            onClick: () {
              Get.toNamed(
                Routes.subscriptionMainScreen,
              );
            },
          ),
          addVerticalSpacing(AppSpacing.large),
          Center(
            child: CustomTextButton(
              text: "Cancel Subscription ",
              color: context.isDarkMode
                  ? context.secondaryColor
                  : context.violetColor,
              onClick: () {
                ref
                    .read(subscriptionProvider.notifier)
                    .openCancelSubscriptionSheet();
              },
            ),
          )
        ]),
      ),
    );
  }
}

class _PlanInfoBuilder extends ConsumerWidget {
  const _PlanInfoBuilder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.all(14.21),
      height: 98,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.66),
        color: context.isDarkMode
            ? ThemeColors.darkIconBoxColor
            : context.secondaryColor.withValues(alpha: 0.45),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SvgPicture.asset(
          AppImage.crownThinIcon,
          height: 29.8,
        ),
        addHorizontalSpacing(AppSpacing.small),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(
                  width: 171,
                  child: CustomText(
                    text: "1 month Premium subscription",
                    size: 16,
                    color: context.blackColor,
                    fontFamily: "Lato",
                  ),
                ),
                addVerticalSpacing(AppSpacing.xSmall),
                CustomText(
                  text:
                      "Next billing: ${DateFormat("MMMM dd, y").format(DateTime.now())}",
                  // text: "Next billing: November 24, 2025",
                  size: 12,
                  color: context.textSecondaryColor.withValues(alpha: 0.6),
                  fontFamily: "Lato",
                ),
              ]),
        ),
      ]),
    );
  }
}

class _FreePlanInfoBuilder extends ConsumerWidget {
  const _FreePlanInfoBuilder();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        // Get.toNamed(
        //   Routes.boostProfileMainScreen,
        // );
      },
      child: Container(
        padding: EdgeInsets.all(14.21),
        height: 70.67,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10.66),
          color: context.isDarkMode
              ? ThemeColors.darkIconBoxColor
              : context.secondaryColor.withValues(alpha: 0.45),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
          Image.asset(
            AppImage.swipeHand,
            width: 24.8,
          ),
          addHorizontalSpacing(AppSpacing.small),
          Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  CustomText(
                    text: "You are in the free mode",
                    size: 16,
                    color: context.blackColor,
                    fontFamily: "Lato",
                  ),
                  CustomText(
                    text: "Expires in 14 days",
                    // text: "Next billing: November 24, 2025",
                    size: 13,
                    color: context.textSecondaryColor.withValues(alpha: 0.6),
                    fontFamily: "Lato",
                  ),
                ]),
          ),
        ]),
      ),
    );
  }
}
