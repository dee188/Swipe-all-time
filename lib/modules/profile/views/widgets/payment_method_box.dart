import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/profile/data/state/account_info_state.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';

class PaymentMethodBox extends ConsumerWidget {
  const PaymentMethodBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Select payment method",
          size: 15.sp,
          weight: FontWeight.w600,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(AppSpacing.medium),
        Platform.isIOS
            ? PayItemBox(method: PaymentMethod.applePay)
            : PayItemBox(method: PaymentMethod.googlePay),
        addVerticalSpacing(AppSpacing.medium),
      ],
    );
  }
}

class PayItemBox extends ConsumerWidget {
  final PaymentMethod method;
  final double? spacer;

  const PayItemBox({
    super.key,
    required this.method,
    this.spacer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AccountInfoState accountInfoState =
        ref.watch(accountSettingsProvider);

    // Compare enum instead of string
    bool isSelected = accountInfoState.paymentMethod == method.label;

    Widget paymentIcon;
    switch (method) {
      case PaymentMethod.card:
        paymentIcon = Row(
          children: [
            ThemedImage(
              lightImage: AppImage.visa,
              darkImage: AppImage.visaBlack,
              height: 24.h,
            ),
            addHorizontalSpacing(AppSpacing.small),
            ThemedImage(
              lightImage: AppImage.amex,
              darkImage: AppImage.amexBlack,
              height: 24.h,
            ),
            addHorizontalSpacing(AppSpacing.small),
            ThemedImage(
              lightImage: AppImage.discover,
              darkImage: AppImage.discoverBlack,
              height: 24.h,
            ),
            addHorizontalSpacing(AppSpacing.small),
            ThemedImage(
              lightImage: AppImage.mastercard,
              darkImage: AppImage.mastercardBlack,
              height: 24.h,
            ),
          ],
        );
        break;

      case PaymentMethod.applePay:
        paymentIcon = ThemedImage(
          lightImage: AppImage.applePay,
          darkImage: AppImage.applePayBlack,
          height: 28.h,
        );
        break;

      case PaymentMethod.googlePay:
        paymentIcon = ThemedImage(
          lightImage: AppImage.googlePay,
          darkImage: AppImage.googlePayBlack,
          height: 28.h,
        );
        break;
    }

    return GestureDetector(
      onTap: () {
        ref.read(accountSettingsProvider.notifier).updateAccountInfo({
          "paymentMethod": method.label,
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 20.h),
        decoration: BoxDecoration(
          color: context.whiteColor,
          borderRadius: BorderRadius.circular(60),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  height: 15.h,
                  width: 15.w,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? context.isDarkMode
                            ? Colors.white
                            : context.violetColor
                        : context.whiteColor,
                    border: Border.all(
                      color: isSelected
                          ? context.violetColor
                          : context.textGreyColor,
                      width: 1.w,
                    ),
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
                addHorizontalSpacing(AppSpacing.small),
                CustomText(
                  text: method.label,
                  color: isSelected && !context.isDarkMode
                      ? context.primaryColor
                      : context.blackColor,
                  size: 16.sp,
                  fontFamily: "Lato",
                ),
              ],
            ),
            paymentIcon,
          ],
        ),
      ),
    );
  }
}

enum PaymentMethod {
  card,
  applePay,
  googlePay,
}

extension PaymentMethodX on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.card:
        return "Card";
      case PaymentMethod.applePay:
        return "Apple Pay";
      case PaymentMethod.googlePay:
        return "Google Pay";
    }
  }
}
