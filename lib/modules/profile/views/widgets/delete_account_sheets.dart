import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

import '../account_settings/account_settings_provider.dart';

class DeleteAccountEmailConfirmationBottomSheetBox extends HookConsumerWidget {
  const DeleteAccountEmailConfirmationBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final notifier = ref.read(profileViewModelProvider.notifier);
    final reason = ref.watch(accountSettingsProvider).deleteAccountReason ?? '';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          AppImage.deleteAccount,
          height: 153,
        ),
        addVerticalSpacing(AppSpacing.medium),
        CustomText(
          text: "Are you sure you want to delete your account?",
          weight: FontWeight.w700,
          fontFamily: "Lato",
          size: 24,
          letterHeight: 1.2,
          color: context.blackColor,
          letterSpacing: -1,
          isCenter: true,
        ),
        addVerticalSpacing(AppSpacing.small),
        SizedBox(
          width: 334.w,
          child: CustomText(
            text:
                "Deleting you account takes down your profile totalling from Swipe",
            fontFamily: "Lato",
            size: 18,
            color: context.ashColor,
            letterHeight: 1.2,
            letterSpacing: -.5,
            isCenter: true,
          ),
        ),
        addVerticalSpacing(AppSpacing.large),
        SwipeButton(
          width: 200,
          text: "Delete",
          loading: state.isDeletingAccount,
          onClick: () async {
            await notifier.deleteAccount(
              context,
              reason: reason,
            );
          },
        ),
        addVerticalSpacing(AppSpacing.medium),
        CustomTextButton(
          text: "No",
          textSize: 16.sp,
          color: context.blackColor,
          weight: FontWeight.w600,
          onClick: () {
            Get.back();
          },
        ),
        addVerticalSpacing(20),
      ],
    );
  }
}
