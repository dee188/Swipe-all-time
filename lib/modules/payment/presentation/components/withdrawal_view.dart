import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/presentation/widgets/wallet_widget.dart';

class WithdrawView extends HookConsumerWidget {
  const WithdrawView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentViewModelProvider);
    // final notifier = ref.read(paymentViewModelProvider.notifier);

    final amount = useState("0.00");
    final errorMessage = useState<String?>(null);

    final keys = [
      "1",
      "2",
      "3",
      "4",
      "5",
      "6",
      "7",
      "8",
      "9",
      ".",
      "0",
      "←",
    ];

    void validateAmount() {
      final enteredAmount = double.tryParse(amount.value) ?? 0;
      final balance = paymentState.walletData?.data?.currentBalance ?? 0;

      if (enteredAmount > balance) {
        errorMessage.value =
            "Your account balance is lower than your withdrawal amount.";
      } else if (enteredAmount <= 0) {
        errorMessage.value = null; // don’t nag on empty/zero
      } else {
        errorMessage.value = null;
      }
    }

    void onKeyTap(String key) {
      String current = amount.value;

      if (key == "←") {
        // backspace
        if (current.length > 1) {
          current = current.substring(0, current.length - 1);
        } else {
          current = "0";
        }
      } else if (key == ".") {
        if (!current.contains(".")) {
          current += ".";
        }
      } else {
        if (current == "0.00" || current == "0") {
          current = key;
        } else {
          current += key;
        }
      }

      // Ensure valid decimal precision (max 2 digits)
      if (current.contains(".")) {
        final parts = current.split(".");
        if (parts.length > 1 && parts[1].length > 2) {
          current = "${parts[0]}.${parts[1].substring(0, 2)}";
        }
      }

      // Reformat to 2 decimal places
      final parsed = double.tryParse(current) ?? 0;
      current = parsed.toStringAsFixed(2);

      amount.value = current;
      validateAmount();
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: const AppBarTitleText(label: "Withdraw"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: context.backgroundColor,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwipeButton(
            text: "Send Request",
            width: 1.sw,
            onClick: () {
              final enteredAmount = double.tryParse(amount.value) ?? 0;
              final balance =
                  paymentState.walletData?.data?.currentBalance ?? 0;

              if (enteredAmount > balance) {
                errorMessage.value =
                    "Your account balance is lower than your withdrawal amount.";
              } else if (enteredAmount <= 0) {
                errorMessage.value = "Please enter a valid withdrawal amount.";
              } else {
                errorMessage.value = null;
                showWithdrawSummary(context, enteredAmount);
              }
            },
          ),
          addVerticalSpacing(20),
        ],
      ).paddingSymmetric(horizontal: 20),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Amount display
          Padding(
            padding: EdgeInsets.only(top: 60.h),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 300),
              style: TextStyle(
                fontSize: 32.sp,
                fontWeight: FontWeight.w700,
                color: errorMessage.value != null
                    ? Colors.red
                    : context.blackColor,
              ),
              child: Text("\$${amount.value}"),
            ),
          ),
          Column(
            children: [
              CustomText(
                text: "Enter the amount you want to withdraw",
                size: 16.sp,
                weight: FontWeight.w400,
                color: context.ashColor,
              ),
              addVerticalSpacing(6),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.2),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: errorMessage.value != null
                    ? CustomText(
                        key: ValueKey(errorMessage.value),
                        text: errorMessage.value!,
                        size: 12.sp,
                        weight: FontWeight.w400,
                        color: Colors.red,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),

          // Keypad
          Padding(
            padding: EdgeInsets.only(bottom: 40.h),
            child: GridView.builder(
              shrinkWrap: true,
              itemCount: keys.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 20,
                crossAxisSpacing: 40,
              ),
              padding: EdgeInsets.symmetric(horizontal: 60.w),
              itemBuilder: (context, index) {
                final key = keys[index];
                return GestureDetector(
                  onTap: () => onKeyTap(key),
                  child: Center(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 30.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 1.w,
                          color: context.ashColor.withValues(alpha: .4),
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: CustomText(
                        text: key,
                        size: 26.sp,
                        isCenter: true,
                        weight: FontWeight.w500,
                        color: context.blackColor,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/utils/constants/constants.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
// import 'package:swipe/modules/payment/presentation/widgets/wallet_widget.dart';

// class WithdrawView extends HookConsumerWidget {
//   const WithdrawView({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final paymentState = ref.watch(paymentViewModelProvider);
//     final notifier = ref.read(paymentViewModelProvider.notifier);
//     final controller = useTextEditingController();

//     final hasError = paymentState.errorMessage != null &&
//         paymentState.errorMessage!.isNotEmpty;

//     return Scaffold(
//       backgroundColor: context.backgroundColor,
//       appBar: AppBar(
//         title: const AppBarTitleText(label: "Withdraw"),
//         centerTitle: true,
//         elevation: 0,
//         backgroundColor: context.backgroundColor,
//       ),
//       body: Padding(
//         padding: EdgeInsets.all(Constants.pageHorizontalPadding),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             addVerticalSpacing(AppSpacing.xxLarge),

//             // Amount text
//             CustomText(
//               text: "\$${controller.text.isEmpty ? "0" : controller.text}",
//               size: 32.sp,
//               weight: FontWeight.w700,
//               color: hasError ? Colors.red : context.blackColor,
//             ),

//             addVerticalSpacing(AppSpacing.small),

//             // Caption
//             CustomText(
//               text: "Enter the amount you want to withdraw",
//               size: 14.sp,
//               color: context.ashColor,
//             ),

//             // Inline error below caption
//             if (hasError) ...[
//               addVerticalSpacing(AppSpacing.small),
//               CustomText(
//                 text: paymentState.errorMessage!,
//                 size: 13.sp,
//                 color: Colors.red,
//                 weight: FontWeight.w500,
//               ),
//             ],

//             addVerticalSpacing(AppSpacing.large),

//             // Numeric Input
//             Center(child: _AmountInputField(controller: controller)),

//             addVerticalSpacing(AppSpacing.large),

//             // CTA Button
//             SwipeButton(
//               text: "Send Request",
//               width: 1.sw,
//               onClick: () {
//                 final amount = double.tryParse(controller.text) ?? 0;
//                 final balance = paymentState.walletData?.currentBalance ?? 0;

//                 if (amount > balance) {
//                   notifier.showMessageDialog(
//                     "Your account balance is lower than your withdrawal amount",
//                   );
//                 } else {
//                   showWithdrawSummary(context, amount);
//                 }
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

// class _AmountInputField extends StatelessWidget {
//   final TextEditingController controller;
//   const _AmountInputField({required this.controller});

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         crossAxisAlignment: CrossAxisAlignment.baseline,
//         textBaseline: TextBaseline.alphabetic,
//         children: [
//           Text(
//             "\$",
//             style: TextStyle(
//               fontSize: 32.sp,
//               fontWeight: FontWeight.w700,
//               color: context.blackColor,
//             ),
//           ),
//           SizedBox(width: 6.w),
//           ConstrainedBox(
//             constraints: BoxConstraints(maxWidth: 1.sw * 0.7),
//             child: TextField(
//               controller: controller,
//               autofocus: true,
//               keyboardType: TextInputType.number,
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 fontSize: 32.sp,
//                 fontWeight: FontWeight.w700,
//                 color: context.blackColor,
//               ),
//               decoration: const InputDecoration(
//                 isCollapsed: true,
//                 border: InputBorder.none,
//                 hintText: "0",
//               ),
//               inputFormatters: [
//                 FilteringTextInputFormatter.digitsOnly,
//                 ThousandsSeparatorInputFormatter(),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
