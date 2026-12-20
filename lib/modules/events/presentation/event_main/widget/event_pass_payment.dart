import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pay/pay.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/loading_widget.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/swipe_button.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';
import 'package:swipe/modules/profile/views/components/plan_view.dart';
import 'package:swipe/modules/profile/views/widgets/payment_method_box.dart';
import 'package:swipe/modules/payment/presentation/widgets/payment_success_widget.dart';

class EventPassPaymentSheet extends ConsumerWidget {
  final Widget planInfoBuilder;
  final double price;
  final String currency;
  final String productId;
  final String receiverId;
  final PaymentType paymentType;
  final Function? onPayment;

  const EventPassPaymentSheet({
    super.key,
    required this.price,
    required this.currency,
    required this.planInfoBuilder,
    required this.productId,
    required this.receiverId,
    this.paymentType = PaymentType.events,
    this.onPayment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentViewModelProvider);
    final payConfigs = ref.watch(payConfigProvider);

    // If price is 0, show custom button for free booking
    if (price == 0) {
      return Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(AppSpacing.medium),
              planInfoBuilder,
              addVerticalSpacing(AppSpacing.medium),
              SwipeButton(
                width: 200,
                text: "Proceed to book",
                loading: paymentState.isTriggeringPayment,
                textColor:
                    context.isDarkMode ? ThemeColors.darkIconBoxColor : null,
                onClick: () => onPayment?.call(),
              ),
              addVerticalSpacing(AppSpacing.medium),
            ],
          ),
        ],
      );
    }

    final cleanPrice = price.toString().replaceAll(RegExp(r'[^0-9.]'), '');

    if (paymentState.isSuccess) {
      return PaymentSuccessWidget(
        onDone: () => Get.back(),
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(AppSpacing.medium),
            planInfoBuilder,
            addVerticalSpacing(AppSpacing.medium),
            PaymentMethodBox(),
            addVerticalSpacing(AppSpacing.medium),

            // Native payment buttons
            payConfigs.when(
              loading: () => SizedBox(
                height: 55.h,
                child: Center(
                  child: LoadingWidget(
                    color: context.primaryColor,
                  ),
                ),
              ),
              error: (err, _) => SwipeButton(
                width: 200,
                text: "Pay ${formatMoney(
                  amount: price.toString(),
                  digitDecimal: 2,
                  currency: currency,
                )}",
                loading: paymentState.isTriggeringPayment,
                textColor:
                    context.isDarkMode ? ThemeColors.darkIconBoxColor : null,
                onClick: () => onPayment?.call(),
              ),
              data: (config) {
                final notifier = ref.read(paymentViewModelProvider.notifier);

                final paymentItems = [
                  PaymentItem(
                    label: 'Event Pass',
                    amount: cleanPrice,
                    status: PaymentItemStatus.final_price,
                  ),
                ];

                if (Platform.isAndroid) {
                  return SizedBox(
                    height: 55.h,
                    child: GooglePayButton(
                      paymentConfiguration: config.googlePay,
                      paymentItems: paymentItems,
                      type: GooglePayButtonType.pay,
                      onPaymentResult: (paymentResult) async {
                        await notifier.confirmNativePayment(
                          paymentResult: paymentResult,
                          provider: PayProvider.google_pay,
                          type: paymentType.value,
                          amount: cleanPrice,
                          currency: currency.toUpperCase(),
                          productId: productId,
                          receiverId: receiverId,
                        );
                      },
                      loadingIndicator: Center(
                        child: LoadingWidget(
                          color: context.primaryColor,
                        ),
                      ),
                    ),
                  );
                }

                return SizedBox(
                  height: 55.h,
                  child: ApplePayButton(
                    paymentConfiguration: config.applePay,
                    paymentItems: paymentItems,
                    type: ApplePayButtonType.buy,
                    width: double.infinity,
                    onPaymentResult: (paymentResult) async {
                      await notifier.confirmNativePayment(
                        paymentResult: paymentResult,
                        provider: PayProvider.apple_pay,
                        type: paymentType.value,
                        amount: cleanPrice,
                        currency: currency.toUpperCase(),
                        productId: productId,
                        receiverId: receiverId,
                      );
                    },
                    loadingIndicator: Center(
                      child: LoadingWidget(
                        color: context.primaryColor,
                      ),
                    ),
                  ),
                );
              },
            ),
            addVerticalSpacing(AppSpacing.medium),
          ],
        ),
      ],
    );
  }
}
