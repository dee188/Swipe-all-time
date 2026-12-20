import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/verification_status_builder.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';
import 'package:swipe/modules/profile/views/components/account_item_box.dart';

class AccountSafetyTabBox extends ConsumerWidget {
  const AccountSafetyTabBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferenceState = ref.watch(settingsPreferenceProvider);
    final String? userStatus = preferenceState.verification;
    final bool isLoading = (preferenceState.isLoading ?? false);

    // Only block on first load (when there's no cached value yet)
    final bool isInitialLoading = isLoading && userStatus == null;

    Widget body = Column(
      children: [
        addVerticalSpacing(AppSpacing.large),
        AccountItemBox(
          label: "Profile",
          avatarColor: HexColor('#F3F3F3'),
          svgPath: AppImage.profileIcon,
          trailing: CustomText(
            text: "Basic",
            size: 14.sp,
            color: context.textGreyColor,
          ),
          onTapped: () => Get.toNamed(Routes.profilePreviewScreen),
        ),
        addVerticalSpacing(AppSpacing.small),
        AccountItemBox(
          label: "Verification",
          avatarColor: HexColor('#F3F3F3'),
          svgPath: AppImage.verificationIcon,
          trailing: VerificationStatusBox(status: userStatus),
          onTapped: () => Get.toNamed(Routes.verificationMainScreen),
        ),
        addVerticalSpacing(AppSpacing.small),
        AccountItemBox(
          label: "Manage Subscription",
          svgPath: AppImage.subscriptionIcon,
          avatarColor: HexColor('#F3F3F3'),
          trailing: Row(
            children: [
              SvgPicture.asset(
                AppImage.crownIcon,
                height: 24.h,
                colorFilter:
                    ColorFilter.mode(HexColor('#AF52DE'), BlendMode.srcIn),
              ),
              addHorizontalSpacing(4.w),
              CustomText(
                text: "Premium",
                size: 14.sp,
                color: context.primaryColor,
              ),
            ],
          ),
          onTapped: () => Get.toNamed(Routes.subscriptionMainScreen),
        ),
        // addVerticalSpacing(AppSpacing.small),
        // AccountItemBox(
        //   label: "Stripe",
        //   svgPath: AppImage.subscriptionIcon,
        //   avatarColor: HexColor('#F3F3F3'),
        //   trailing: Row(
        //     children: [
        //       SvgPicture.asset(
        //         AppImage.crownIcon,
        //         height: 24.h,
        //         colorFilter:
        //             ColorFilter.mode(HexColor('#AF52DE'), BlendMode.srcIn),
        //       ),
        //       addHorizontalSpacing(4.w),
        //       CustomText(
        //         text: "Premium",
        //         size: 14.sp,
        //         color: context.primaryColor,
        //       ),
        //     ],
        //   ),
        //   onTapped: () {
        //     final stripe = ref.read(paymentViewModelProvider.notifier);
        //     stripe.presentPaymentSheet();
        //   },
        // ),
        addVerticalSpacing(AppSpacing.small),
        AccountItemBox(
          label: "My Well-being",
          avatarColor: HexColor('#F3F3F3'),
          svgPath: AppImage.wellbeingIcon,
          hideArrow: false,
          onTapped: () => Get.toNamed(
            Routes.wellBeingMainScreen,
            arguments: true,
          ),
        ),
        addVerticalSpacing(AppSpacing.small),
        AccountItemBox(
          label: "Logout",
          avatarColor: HexColor('#F3F3F3'),
          svgPath: AppImage.logoutIcon,
          hideArrow: true,
          labelColor: Colors.red,
          onTapped: () =>
              ref.read(accountSettingsProvider.notifier).openLogoutDialog(),
        ),
      ],
    );

    // Initial blocking placeholder (very light)
    if (isInitialLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          children: [
            addVerticalSpacing(AppSpacing.large),
            _skeletonRow(context, "Profile"),
            addVerticalSpacing(AppSpacing.small),
            _skeletonRow(context, "Verification"),
            addVerticalSpacing(AppSpacing.small),
            _skeletonRow(context, "Manage Subscription"),
            addVerticalSpacing(AppSpacing.small),
            _skeletonRow(context, "My Well-being"),
            addVerticalSpacing(AppSpacing.small),
            _skeletonRow(context, "Logout"),
          ],
        ),
      );
    }

    // Loaded UI; tiny top overlay spinner if reloading
    return Stack(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: body,
        ),
        if (isLoading)
          Positioned(
            top: 8.h,
            left: 0,
            right: 0,
            child: Center(
              child: SizedBox(
                width: 18.h,
                height: 18.h,
                child: const CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
      ],
    );
  }

  Widget _skeletonRow(BuildContext context, String label) {
    return AccountItemBox(
      label: label,
      avatarColor: HexColor('#F3F3F3'),
      svgPath: AppImage.profileIcon,
      trailing: Container(
        width: 80.w,
        height: 14.h,
        decoration: BoxDecoration(
          color: context.borderColor.withValues(alpha: .3),
          borderRadius: BorderRadius.circular(6.r),
        ),
      ),
      onTapped: () {},
    );
  }
}
