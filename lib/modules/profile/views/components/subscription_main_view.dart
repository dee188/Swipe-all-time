import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/constants/dummy_constants.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class SubscriptionMainView extends HookConsumerWidget {
  const SubscriptionMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileVM = ref.watch(profileViewModelProvider.notifier);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        profileVM.fetchPlans();
      });
      return null;
    }, []);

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
        padding: EdgeInsets.symmetric(horizontal: 25.w),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(AppSpacing.large),
              const _AvatarRow(),
              addVerticalSpacing(AppSpacing.small),
              CustomText(
                text: "Go premium",
                fontFamily: "Lato",
                letterSpacing: -.7,
                weight: FontWeight.w700,
                size: 38,
                color: context.blackColor,
              ),
              addVerticalSpacing(AppSpacing.small),
              CustomText(
                text: "Unlock Exclusive Features with Swipe Premium",
                letterSpacing: -.7,
                weight: FontWeight.w600,
                size: 17,
                letterHeight: 1.3,
                color: context.textGreyColor,
              ),
              addVerticalSpacing(AppSpacing.medium),
              ..._buildPremiumFeatures(),
              addVerticalSpacing(AppSpacing.xLarge),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SwipeBottomStackButton(
        label: "Go premium",
        isClickable: true,
        onClick: () async {
          await Get.toNamed(
            Routes.premiumPlanScreen,
          );
        },
      ).paddingSymmetric(horizontal: 20.w),
    );
  }

  List<Widget> _buildPremiumFeatures() {
    return features.map((feature) {
      return Column(
        children: [
          _PremiumCheckBox(
            label: feature['label']!,
            subtitle: feature['subtitle']!,
          ),
        ],
      );
    }).toList();
  }
}

class _PremiumCheckBox extends StatelessWidget {
  final String label, subtitle;
  const _PremiumCheckBox({
    required this.label,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.small + 2),
      width: double.infinity,
      alignment: Alignment.centerLeft,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                AppImage.markCheckIcon,
              ).paddingOnly(top: AppSpacing.small),
              addHorizontalSpacing(AppSpacing.medium),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: label,
                      size: 18,
                      color: context.blackColor,
                      weight: FontWeight.w500,
                      fontFamily: "Lato",
                    ),
                    addVerticalSpacing(AppSpacing.small),
                    CustomText(
                      text: subtitle,
                      size: 16,
                      letterSpacing: -.5,
                      color: context.ashColor,
                      fontFamily: "Lato",
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AvatarRow extends StatelessWidget {
  const _AvatarRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        ThemedImage(
          lightImage: AppImage.avatarOnePremium,
          darkImage: AppImage.avatarOneBlackPremium,
          height: 60,
        ),
        addHorizontalSpacing(AppSpacing.medium),
        ThemedImage(
          lightImage: AppImage.avatarTwoPremium,
          darkImage: AppImage.avatarTwoBlackPremium,
          height: 60,
        ),
        addHorizontalSpacing(AppSpacing.medium),
        ThemedImage(
          lightImage: AppImage.avatarThreePremium,
          darkImage: AppImage.avatarThreeBlackPremium,
          height: 70,
        ),
      ],
    );
  }
}
