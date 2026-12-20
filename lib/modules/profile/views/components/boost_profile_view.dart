import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/constants/dummy_constants.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';

class BoostProfileMainView extends StatelessWidget {
  const BoostProfileMainView({super.key});

  @override
  Widget build(BuildContext context) {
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
        padding:
            EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(AppSpacing.large),
              const _AvatarRow(),
              addVerticalSpacing(AppSpacing.small),
              CustomText(
                text: "Profile boost",
                fontFamily: "Lato",
                letterSpacing: -.7,
                weight: FontWeight.w700,
                size: 38,
                color: context.blackColor,
              ),
              addVerticalSpacing(AppSpacing.small),
              CustomText(
                text:
                    "Get more visibility by boosting your profile to appear at the top of potential results.",
                letterSpacing: -.7,
                weight: FontWeight.w600,
                size: 17,
                letterHeight: 1.3,
                color: context.textGreyColor,
              ),
              addVerticalSpacing(AppSpacing.large),
              CustomText(
                text: "Select a plan",
                letterSpacing: 0,
                weight: FontWeight.w500,
                size: 16,
                fontFamily: "Lato",
                color: context.blackColor,
              ),
              addVerticalSpacing(AppSpacing.medium),
              ..._buildProfileBoosters(),
              addVerticalSpacing(AppSpacing.xLarge),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildProfileBoosters() {
    return profileBoostPlans.map((feature) {
      return Column(
        children: [
          _ProfileBoostPlanBox(
            times: feature.times,
            price: feature.price,
            recommended: feature.recommended,
          ),
          addVerticalSpacing(AppSpacing.medium),
        ],
      );
    }).toList();
  }
}

// class _PlanInfoBuilder extends ConsumerWidget {
//   const _PlanInfoBuilder();

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 15.w),
//       height: 90.h,
//       width: 1.sw,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10.r),
//         color: context.whiteColor,
//       ),
//       child: Row(
//         children: [
//           SvgPicture.asset(
//             AppImage.boostIcon,
//             height: 54.h,
//           ),
//           addHorizontalSpacing(AppSpacing.medium),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 CustomText(
//                   text: "x3 profile boost",
//                   size: 15.sp,
//                   weight: FontWeight.w600,
//                   color: context.blackColor,
//                   fontFamily: "Lato",
//                 ),
//                 CustomText(
//                   text: "Swipe: Dating\nSubscription: ",
//                   size: 12.sp,
//                   color: context.textSecondaryColor.withValues(alpha: 0.6),
//                   fontFamily: "Lato",
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

class _ProfileBoostPlanBox extends ConsumerWidget {
  final int times;
  final String price;
  final bool recommended;

  const _ProfileBoostPlanBox({
    required this.times,
    required this.price,
    this.recommended = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentNotifier = ref.read(paymentViewModelProvider.notifier);
    final paymentState = ref.watch(paymentViewModelProvider);

    // Clean and split price for UI & Stripe
    final cleanPrice = price.replaceAll("\$", "").trim();
    final prices = cleanPrice.split(".");

    final isLoading =
        paymentState.isTriggeringPayment || paymentState.isStripePaying;
    Future<void> handlePayment() async {
      // ✅ Show global loader
      HelperFunctions.showPageLoader(context);
      if (isLoading) return;
      try {
        await paymentNotifier.initPaymentSheet(
          type: PaymentType.subscription.value,
          amount: cleanPrice,
          currency: CurrencyEnum.usd.code,
          merchantName: "Swipe Boost",
          productId: times.toString(),
          receiverId: ApiConstants.paymentReceiverId,
        );
      } catch (e) {
        ToastNotification.showSimpleNotification(
          title: "❌ Payment failed: ${e.toString()}",
        );
      } finally {
        // ✅ Hide loader when done
        Get.close(1);
      }
    }

    return Stack(
      children: [
        GestureDetector(
          onTap: handlePayment,
          child: Container(
            height: 80.h,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: HexColor("#E6E7EC").withValues(
                  alpha: context.isDarkMode ? 0.2 : 1,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left side
                Row(
                  children: [
                    CircleAvatar(
                      radius: 20.r,
                      backgroundColor: context.iconBoxColor,
                      child: SvgPicture.asset(
                        AppImage.flashIcon,
                        colorFilter: context.isDarkMode
                            ? ColorFilter.mode(
                                context.secondaryColor,
                                BlendMode.srcIn,
                              )
                            : null,
                      ),
                    ),
                    addHorizontalSpacing(AppSpacing.medium),
                    RichTextWidget(
                      texts: [
                        BaseText(
                          text: "x",
                          style: GoogleFonts.lato(
                            fontSize: 16.sp,
                            color: context.blackColor,
                          ),
                        ),
                        BaseText(
                          text: "$times",
                          style: GoogleFonts.lato(
                            fontSize: 30.sp,
                            color: context.blackColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Right side (price)
                RichTextWidget(
                  texts: [
                    BaseText(
                      text: "\$${prices.first}",
                      style: GoogleFonts.lato(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.w600,
                        color: context.isDarkMode
                            ? context.secondaryColor
                            : context.violetColor,
                      ),
                    ),
                    if (prices.length > 1)
                      BaseText(
                        text: ".${prices.last}",
                        style: GoogleFonts.lato(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: context.blackColor,
                        ),
                      ),
                    BaseText(
                      text: " each",
                      style: GoogleFonts.lato(
                        fontSize: 12.sp,
                        color: context.blackColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        // Recommended badge
        if (recommended)
          Positioned(
            top: 0,
            right: 10.w,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: 8.w,
                vertical: 4.h,
              ),
              decoration: BoxDecoration(
                color: context.violetColor,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                "Recommended",
                style: GoogleFonts.lato(
                  fontSize: 10.sp,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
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
          height: 60.h,
        ),
        addHorizontalSpacing(AppSpacing.medium),
        ThemedImage(
          lightImage: AppImage.avatarTwoPremium,
          darkImage: AppImage.avatarTwoBlackPremium,
          height: 60.h,
        ),
        addHorizontalSpacing(AppSpacing.medium),
        ThemedImage(
          lightImage: AppImage.avatarThreePremium,
          darkImage: AppImage.avatarThreeBlackPremium,
          height: 70.h,
        ),
      ],
    );
  }
}
