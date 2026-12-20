import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/payment/data/model/therapist_wallet.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/presentation/components/withdrawal_view.dart';

class WalletView extends ConsumerWidget {
  const WalletView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentState = ref.watch(paymentViewModelProvider);

    // ---------------- SAFE BALANCE EXTRACTION ----------------
    final rawBalance = paymentState.walletData?.data?.currentBalance;

    // Backend returns cents → Convert to dollars
    final double balance = rawBalance != null ? rawBalance / 100 : 0.0;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ------------------- TOP PURPLE CARD -------------------
          Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(20.w, 50.h, 20.w, 30.h),
            decoration: BoxDecoration(
              color: context.primaryColor,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Back + Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Back button
                    InkWell(
                      onTap: () => Get.back(),
                      child: Container(
                        height: 40.w,
                        width: 40.w,
                        decoration: BoxDecoration(
                          color: context.whiteColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Icon(
                            Icons.arrow_back,
                            color: context.whiteColor,
                          ),
                        ),
                      ),
                    ),
                    CustomText(
                      text: "Wallet",
                      fontFamily: "Lato",
                      weight: FontWeight.w700,
                      size: 16.sp,
                      color: context.whiteColor,
                    ),
                    SizedBox(width: 40.w), // to balance row
                  ],
                ),

                addVerticalSpacing(AppSpacing.large),

                // Balance
                CustomText(
                  text: "\$${balance.toStringAsFixed(2)}",
                  size: 45.sp,
                  weight: FontWeight.w700,
                  color: context.whiteColor,
                ),

                addVerticalSpacing(AppSpacing.medium),

                // Request Withdraw Button
                InkWell(
                  onTap: () => Get.to(() => const WithdrawView()),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 20.w,
                      vertical: 12.h,
                    ),
                    decoration: BoxDecoration(
                      color: context.secondaryColor,
                      borderRadius: BorderRadius.circular(50.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.asset(
                          AppImage.atmWithdraw,
                          height: 40.h,
                        ),
                        SizedBox(width: 8.w),
                        CustomText(
                          text: "Request Withdraw",
                          size: 14.sp,
                          weight: FontWeight.w700,
                          color: context.blackColor,
                        ),
                      ],
                    ),
                  ),
                ),
                addVerticalSpacing(AppSpacing.large),
              ],
            ),
          ),

          // ------------------- TRANSACTION HISTORY -------------------
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
                vertical: AppSpacing.medium,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: "Transaction History",
                    size: 14.sp,
                    weight: FontWeight.w600,
                    color: context.ashColor,
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  Expanded(
                    child: ListView.builder(
                      itemCount:
                          paymentState.walletData?.data?.history?.length ?? 0,
                      itemBuilder: (context, index) {
                        final txn =
                            paymentState.walletData!.data!.history![index];
                        return _TransactionTile(txn: txn);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final History txn;
  const _TransactionTile({required this.txn});

  @override
  Widget build(BuildContext context) {
    // Safe formatted amount
    final double amount =
        txn.amount != null ? txn.amount!.toDouble() / 100 : 0.0;

    final isSuccess = txn.type?.toLowerCase() == "credit";
    return ListTile(
      leading: SvgPicture.asset(AppImage.requestWithdraw),
      title: CustomText(
        text: txn.source ?? '',
        size: 14.sp,
        weight: FontWeight.w600,
      ),
      subtitle: CustomText(
        text: txn.createdAt.toString(),
        size: 12.sp,
        color: context.ashColor,
      ),
      trailing: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CustomText(
            text: "\$${amount.toStringAsFixed(2)}",
            size: 14.sp,
            weight: FontWeight.w700,
            color: isSuccess ? Colors.green : Colors.red,
          ),
          CustomText(
            text: txn.type!,
            size: 11.sp,
            color: isSuccess ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }
}
