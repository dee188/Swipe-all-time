import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/context_extensions.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/swipe_button.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';

import 'payment_method_box.dart';

class PremiumPaymentTypeSelectionBottomSheetBox extends ConsumerWidget {
  final Widget planInfoBuilder;
  final double price;
  final String currency;
  final Function onPayment;
  const PremiumPaymentTypeSelectionBottomSheetBox({
    super.key,
    required this.price,
    required this.currency,
    required this.planInfoBuilder,
    required this.onPayment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentViewModelProvider);
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(
              AppSpacing.medium,
            ),
            planInfoBuilder,
            addVerticalSpacing(AppSpacing.medium),
            PaymentMethodBox(),
            addVerticalSpacing(AppSpacing.medium),
            SwipeButton(
              width: 200,
              text: "Pay ${formatMoney(
                amount: price.toString(),
                digitDecimal: 2,
                currency: currency,
              )}",
              textColor:
                  context.isDarkMode ? ThemeColors.darkIconBoxColor : null,
              loading: paymentState.isTriggeringPayment ||
                  paymentState.isStripePaying,
              onClick: () => onPayment.call(),
            ),
            addVerticalSpacing(AppSpacing.medium),
          ],
        ),
      ],
    );
  }
}
