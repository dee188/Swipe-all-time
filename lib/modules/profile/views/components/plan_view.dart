// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:flutter_svg/flutter_svg.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:pay/pay.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/widget/loading_widget.dart';
// import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
// import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';
// import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
// import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';
// import 'package:swipe/modules/profile/views/widgets/subscription_widget_exporter.dart';

// class PremiumPlanView extends HookConsumerWidget {
//   const PremiumPlanView({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final profileVM = ref.watch(profileViewModelProvider.notifier);
//     final profileState = ref.watch(profileViewModelProvider);
//     final accountInfo = ref.watch(accountSettingsProvider);
//     final accountNotifier = ref.read(accountSettingsProvider.notifier);

//     // ----------------------------
//     // Load Pay Configurations (no hooks)
//     // ----------------------------
//     final payConfigs = ref.watch(payConfigProvider);

//     // ----------------------------
//     // Fetch plans once
//     // ----------------------------
//     useEffect(() {
//       WidgetsBinding.instance.addPostFrameCallback((_) async {
//         await profileVM.fetchPlans();

//         final plans =
//             ref.read(profileViewModelProvider).plansModelRes?.data ?? [];

//         if (plans.isNotEmpty) {
//           final recommended = plans.firstWhere(
//             (p) => p.recommended == true,
//             orElse: () => plans[0],
//           );

//           accountNotifier.updateSelectedPlan(pickedPlan: recommended);
//         }
//       });

//       return null;
//     }, []);

//     final plans = profileState.plansModelRes?.data ?? [];
//     if (plans.isEmpty) {
//       return Scaffold(
//         appBar: AppBar(
//           backgroundColor: context.secondaryColor,
//           leading: GestureDetector(
//             onTap: () => Get.back(),
//             child: SizedBox(
//               height: 24.h,
//               width: 24.w,
//               child: Center(
//                 child: SvgPicture.asset(
//                   AppImage.backIcon,
//                   colorFilter: ColorFilter.mode(
//                     context.primaryColor,
//                     BlendMode.srcIn,
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         body: const Center(child: Text("No premium plans available")),
//       );
//     }

//     final selectedPlan = accountInfo.selectedPremiumPlan ??
//         plans.firstWhere((p) => p.recommended == true);

//     final cleanPrice = selectedPlan.price!.replaceAll(RegExp(r'[^0-9.]'), '');

//     final paymentItems = [
//       PaymentItem(
//         label: PaymentType.subscription.value,
//         amount: cleanPrice,
//         status: PaymentItemStatus.final_price,
//       )
//     ];

//     return Scaffold(
//       backgroundColor: context.backgroundColor,
//       appBar: AppBar(
//         backgroundColor: context.secondaryColor,
//         leading: GestureDetector(
//           onTap: () => Get.back(),
//           child: SizedBox(
//             height: 24.h,
//             width: 24.w,
//             child: Center(
//               child: SvgPicture.asset(
//                 AppImage.backIcon,
//                 colorFilter: ColorFilter.mode(
//                   context.primaryColor,
//                   BlendMode.srcIn,
//                 ),
//               ),
//             ),
//           ),
//         ),
//       ),

//       // ----------------------------
//       // Page Content
//       // ----------------------------
//       body: Stack(
//         children: [
//           Column(
//             children: [
//               Container(
//                 height: 0.26.sh,
//                 width: 1.sw,
//                 color: context.secondaryColor,
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.start,
//                   children: [
//                     SvgPicture.asset(AppImage.crownThinIcon, height: 50.h),
//                     Text(
//                       "Go premium",
//                       style: TextStyle(
//                         fontSize: 38.sp,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                     Text(
//                       "Unlock Exclusive Features - ${selectedPlan.duration}",
//                       style: TextStyle(
//                         fontSize: 18.sp,
//                         fontWeight: FontWeight.w600,
//                         color: context.violetColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 child: ListView(
//                   padding: EdgeInsets.all(20.w),
//                   children: selectedPlan.features!
//                       .map((f) => FeatureBox(label: f))
//                       .toList(),
//                 ),
//               ),
//             ],
//           ),
//           Positioned(
//             top: 80.h,
//             left: 10.w,
//             right: 10.w,
//             bottom: 20.h,
//             child: const PremiumPlansBuilder(),
//           )
//         ],
//       ),

//       // ----------------------------
//       // Payment Buttons (SAFE)
//       // ----------------------------
//       bottomNavigationBar: payConfigs.when(
//         loading: () => SizedBox(
//           height: 65,
//           child: Center(
//             child: LoadingWidget(
//               color: context.primaryColor,
//             ),
//           ),
//         ),
//         error: (err, _) => SizedBox(
//           height: 65,
//           child: Center(
//             child: Text(
//               "Failed to load payment configuration",
//               style: TextStyle(color: Colors.red),
//             ),
//           ),
//         ),
//         data: (config) {
//           final notifier = ref.read(paymentViewModelProvider.notifier);

//           if (Platform.isAndroid) {
//             return SizedBox(
//               height: 55.h,
//               child: GooglePayButton(
//                 paymentConfiguration: config.googlePay,
//                 paymentItems: paymentItems,
//                 type: GooglePayButtonType.subscribe,
//                 theme: GooglePayButtonTheme.light,
//                 margin: EdgeInsets.only(bottom: 10.h, left: 20.w, right: 20.w),
//                 onPaymentResult: (paymentResult) {
//                   notifier.handleGooglePayResult(
//                     paymentResult: paymentResult,
//                     cleanAmount: cleanPrice,
//                     productId: selectedPlan.id.toString(),
//                   );
//                 },
//                 loadingIndicator: Center(
//                   child: LoadingWidget(
//                     color: context.primaryColor,
//                   ),
//                 ),
//               ),
//             );
//           }

//           return SizedBox(
//             height: 55.h,
//             child: ApplePayButton(
//               paymentConfiguration: config.applePay,
//               paymentItems: paymentItems,
//               type: ApplePayButtonType.subscribe,
//               style: ApplePayButtonStyle.white,
//               margin: EdgeInsets.only(bottom: 10.h, left: 20.w, right: 20.w),
//               onPaymentResult: (paymentResult) {
//                 notifier.handleApplePayResult(
//                   paymentResult: paymentResult,
//                   cleanAmount: cleanPrice,
//                   productId: selectedPlan.id.toString(),
//                 );
//               },
//               loadingIndicator: Center(
//                 child: LoadingWidget(
//                   color: context.primaryColor,
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pay/pay.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/payment/domain/payment_vm/payment_view_model.dart';
import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_settings/account_settings_provider.dart';
import 'package:swipe/modules/profile/views/widgets/subscription_widget_exporter.dart';

class PremiumPlanView extends HookConsumerWidget {
  const PremiumPlanView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileVM = ref.watch(profileViewModelProvider.notifier);
    final profileState = ref.watch(profileViewModelProvider);

    final accountInfoState = ref.watch(accountSettingsProvider);
    final accountNotifier = ref.read(accountSettingsProvider.notifier);

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await profileVM.fetchPlans();

        final plans =
            ref.read(profileViewModelProvider).plansModelRes?.data ?? [];

        if (plans.isNotEmpty) {
          final recommended = plans.firstWhere(
            (p) => p.recommended == true,
            orElse: () => plans[0],
          );

          // ✅ Automatically set the recommended plan on load
          accountNotifier.updateSelectedPlan(pickedPlan: recommended);
        }
      });
      return null;
    }, []);

    final plans = profileState.plansModelRes?.data ?? [];
    if (plans.isEmpty) {
      return Scaffold(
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
        body: Center(
          child: CustomText(
            text: "No premium plans available",
          ),
        ),
      );
    }

    final selectedPlan = accountInfoState.selectedPremiumPlan ??
        plans.firstWhere(
          (p) => p.recommended == true,
          orElse: () => plans[1],
        );

    return Skeletonizer(
      enabled: profileState.isFetchingPlans,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: AppBar(
          backgroundColor: context.secondaryColor,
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
        body: Stack(
          children: [
            Column(
              children: [
                Container(
                  height: 1.sh * .26,
                  width: 1.sw,
                  color: context.secondaryColor,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(AppImage.crownThinIcon, height: 50.h),
                      addVerticalSpacing(AppSpacing.small),
                      CustomText(
                        text: "Go premium",
                        size: 38.sp,
                        weight: FontWeight.w700,
                        fontFamily: "Lato",
                        letterSpacing: -.5,
                        color: context.isDarkMode
                            ? ThemeColors.darkIconBoxColor
                            : null,
                        letterHeight: 1,
                      ),
                      addVerticalSpacing(AppSpacing.small),
                      Consumer(
                        builder: (context, ref, _) {
                          final accountInfoState =
                              ref.watch(accountSettingsProvider);
                          final plans = ref
                                  .watch(profileViewModelProvider)
                                  .plansModelRes
                                  ?.data ??
                              [];
                          final selectedPlan =
                              accountInfoState.selectedPremiumPlan ??
                                  (plans.isNotEmpty
                                      ? plans.firstWhere(
                                          (p) => p.recommended == true,
                                          orElse: () => plans[1],
                                        )
                                      : null);

                          return SizedBox(
                            width: 345.w,
                            child: CustomText(
                              text: selectedPlan != null
                                  ? "Unlock Exclusive Features with Swipe Premium - ${selectedPlan.duration}"
                                  : "Unlock Exclusive Features with Swipe Premium",
                              size: 18.sp,
                              weight: FontWeight.w600,
                              color: context.violetColor,
                              isCenter: true,
                            ),
                          );
                        },
                      ),
                      addVerticalSpacing(AppSpacing.xxLarge),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: Constants.pageHorizontalPadding,
                      vertical: AppSpacing.xLarge,
                    ),
                    children: selectedPlan.features
                            ?.map((f) => FeatureBox(label: f))
                            .toList() ??
                        [],
                  ),
                ),
              ],
            ),
            // Plan selection overlay
            PremiumPlansBuilder(),
          ],
        ),
        bottomNavigationBar: Consumer(
          builder: (context, ref, _) {
            final paymentState = ref.watch(paymentViewModelProvider);
            final paymentNotifier = ref.read(paymentViewModelProvider.notifier);
            final accountInfoState = ref.watch(accountSettingsProvider);

            final selectedPlan = accountInfoState.selectedPremiumPlan;
            if (selectedPlan == null) {
              return const SizedBox.shrink();
            }

            // Clean price by removing any non-numeric or decimal characters
            final cleanPrice = selectedPlan.price != null
                ? selectedPlan.price!.replaceAll(RegExp(r'[^0-9.]'), '')
                : "0.0";

            return SwipeBottomStackButton(
              label: "Go premium for ${selectedPlan.price}",
              isClickable: true,
              loading: paymentState.isTriggeringPayment ||
                  paymentState.isStripePaying,
              onClick: () async {
                try {
                  if (Platform.isAndroid) {
                    await paymentNotifier.initGooglePayPayment(
                      type: PaymentType.subscription.value,
                      amount: cleanPrice,
                      currency: CurrencyEnum.gbp.code,
                      productId: selectedPlan.id.toString(),
                      receiverId: ApiConstants.paymentReceiverId,
                    );
                  } else if (Platform.isIOS) {
                    await paymentNotifier.initApplePayPayment(
                      type: PaymentType.subscription.value,
                      amount: cleanPrice,
                      currency: CurrencyEnum.gbp.code,
                      productId: selectedPlan.id.toString(),
                      receiverId: ApiConstants.paymentReceiverId,
                    );
                  } else {
                    ToastNotification.showSimpleNotification(
                      title: "Payment not supported on this platform",
                    );
                  }
                } catch (e) {
                  ToastNotification.showSimpleNotification(
                    title: "❌ Payment failed: ${e.toString()}",
                  );
                }
              },
            ).paddingSymmetric(horizontal: 20.w);
          },
        ),
      ),
    );
  }
}

final payConfigProvider = FutureProvider<PaymentConfigBundle>((ref) async {
  final google = await PaymentConfiguration.fromAsset('gpay.json');
  final apple = await PaymentConfiguration.fromAsset('applepay.json');

  return PaymentConfigBundle(
    googlePay: google,
    applePay: apple,
  );
});

class PaymentConfigBundle {
  final PaymentConfiguration googlePay;
  final PaymentConfiguration applePay;

  PaymentConfigBundle({
    required this.googlePay,
    required this.applePay,
  });
}
