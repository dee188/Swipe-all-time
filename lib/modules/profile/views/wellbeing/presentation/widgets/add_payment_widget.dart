// add_payment_method_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/welbeing_notifier.dart';

class AddPaymentMethodSheet extends ConsumerStatefulWidget {
  const AddPaymentMethodSheet({super.key});

  @override
  ConsumerState<AddPaymentMethodSheet> createState() =>
      _AddPaymentMethodSheetState();
}

class _AddPaymentMethodSheetState extends ConsumerState<AddPaymentMethodSheet> {
  final banks = const [
    'Access bank',
    'GTBank',
    'Zenith Bank',
    'First Bank',
    'UBA',
  ];
  late final TextEditingController acctCtrl;

  @override
  void initState() {
    super.initState();
    acctCtrl = TextEditingController();
  }

  @override
  void dispose() {
    acctCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(addPayProvider);
    final vm = ref.read(addPayProvider.notifier);

    // attempt auto-verify when 10+ digits and bank chosen
    void maybeVerify() {
      if (st.canVerify) vm.verifyAccountName();
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(Constants.pageHorizontalPadding, 8,
          Constants.pageHorizontalPadding, 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          addVerticalSpacing(AppSpacing.small),
          Row(
            children: [
              Expanded(
                child: CustomText(
                  text: "Link new account",
                  size: 18,
                  weight: FontWeight.w800,
                  color: context.blackColor,
                ),
              ),
              // close icon is provided by your bottom sheet wrapper; omit if duplicated
            ],
          ),
          addVerticalSpacing(AppSpacing.medium),

          CustomLabelDropDown(
            labelText: "Select bank",
            hintText: "Select bank",
            items: banks,
            selectedText: st.bank,
            radius: 30.r,
            onChange: (v) {
              vm.setBank(v);
              maybeVerify();
            },
          ),

          addVerticalSpacing(AppSpacing.medium),

          CustomLabelTextField(
            labelText: "Account number",
            hintText: "0000000000",
            radius: 30.r,
            boxHPadding: 8,
            textCtrl: acctCtrl,
            textInputForm: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(10),
            ],
            onChange: (v) {
              vm.setAccountNumber(v ?? '');
              maybeVerify();
            },
          ),

          addVerticalSpacing(AppSpacing.medium),

          // Account name row like the mock (shows green check when verified)
          Container(
            height: 48.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30.r),
              border: Border.all(color: context.borderColor),
              color: context.whiteColor,
            ),
            child: Row(
              children: [
                Expanded(
                  child: CustomText(
                    text: st.isVerified
                        ? st.accountName!
                        : (st.verifying
                            ? "Resolving account name…"
                            : "Account name"),
                    color: st.isVerified
                        ? context.textBlackColor
                        : context.ashColor,
                    weight: st.isVerified ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                if (st.verifying)
                  const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                else if (st.isVerified)
                  const Icon(Icons.check_circle_rounded,
                      color: Color(0xFF21C55D))
              ],
            ),
          ),

          addVerticalSpacing(AppSpacing.large),

          SwipeButton(
            text: "Add payment method",
            width: 1.sw,
            onClick: st.canSubmit
                ? () async {
                    // processing sheet
                    _showProcessing(context);
                    final ok = await vm.submit();
                    Get.back();
                    if (!mounted) return;
                    if (ok) {
                      if (context.mounted) {
                        _showSuccess(context);
                      }
                    } else {
                      ToastNotification.showSimpleNotification(
                        title: "Could not add payment method. Try again.",
                      );
                    }
                  }
                : null,
          ),
          addVerticalSpacing(AppSpacing.medium),
        ],
      ),
    );
  }

  void _showProcessing(BuildContext context) {
    showSwipeBottomSheet(
      context,
      canDismiss: false,
      child: const _ProcessingSheet(),
    );
  }

  void _showSuccess(BuildContext context) {
    showSwipeBottomSheet(
      context,
      canDismiss: true,
      showCloseIcon: true,
      child: const _SuccessSheet(),
    );
  }
}

class _ProcessingSheet extends StatelessWidget {
  const _ProcessingSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(Constants.pageHorizontalPadding, 30,
          Constants.pageHorizontalPadding, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            height: 48,
            width: 48,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          addVerticalSpacing(16),
          CustomText(
            text: "Processing",
            size: 16,
            weight: FontWeight.w700,
            color: context.blackColor,
          ),
          addVerticalSpacing(6),
          CustomText(
            text: "Please hold while we process your request.",
            size: 12.sp,
            color: context.ashColor,
            isCenter: true,
          ),
        ],
      ),
    );
  }
}

class _SuccessSheet extends StatelessWidget {
  const _SuccessSheet();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(Constants.pageHorizontalPadding, 30,
          Constants.pageHorizontalPadding, 30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // You can replace with your purple handshake asset
          Icon(Icons.handshake_outlined, size: 56, color: HexColor("#6D53F4")),
          addVerticalSpacing(16),
          CustomText(
            text: "Payment method added",
            size: 16,
            weight: FontWeight.w700,
            color: context.blackColor,
          ),
          addVerticalSpacing(6),
          CustomText(
            text: "You have successfully added your payment method.",
            size: 12,
            color: context.ashColor,
            isCenter: true,
          ),
          addVerticalSpacing(20),
          SwipeButton(
            text: "Done",
            width: 1.sw,
            onClick: () => Navigator.of(context).maybePop(),
          )
        ],
      ),
    );
  }
}
