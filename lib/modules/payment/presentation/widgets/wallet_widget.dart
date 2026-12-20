import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

void showWithdrawSummary(BuildContext context, double amount) {
  showSwipeBottomSheet(
    context,
    canDismiss: true,
    showCloseIcon: true,
    child: Padding(
      padding: EdgeInsets.all(20.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: "Withdrawal Summary",
            size: 18.sp,
            weight: FontWeight.w700,
          ),
          addVerticalSpacing(AppSpacing.medium),
          AccountTile(
              account: "Adekunle Emeka",
              bank: "Access Bank",
              number: "1234567890"),
          addVerticalSpacing(AppSpacing.medium),
          CustomText(
            text: "\$$amount",
            size: 22.sp,
            weight: FontWeight.w700,
          ),
          addVerticalSpacing(AppSpacing.large),
          SwipeButton(
            text: "Confirm Request",
            width: 1.sw,
            onClick: () {
              // Call API → notifier.withdraw(amount)
            },
          ),
        ],
      ),
    ),
  );
}

class AccountTile extends StatelessWidget {
  final String account;
  final String bank;
  final String number;
  const AccountTile({
    super.key,
    required this.account,
    required this.bank,
    required this.number,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: context.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: HexColor("#ECECEC")),
      ),
      child: Row(
        children: [
          const Icon(Icons.account_balance, color: Colors.purple),
          addHorizontalSpacing(12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(text: account, weight: FontWeight.w600),
                CustomText(
                    text: "$number - $bank", size: 12, color: context.ashColor),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat.decimalPattern();

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    // Remove any existing commas
    String digitsOnly = newValue.text.replaceAll(',', '');

    // Parse to int safely
    final int? value = int.tryParse(digitsOnly);
    if (value == null) return oldValue;

    final newText = _formatter.format(value);

    // Maintain cursor at the end
    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
