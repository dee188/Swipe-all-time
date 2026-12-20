import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:pay/pay.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/app_analytics.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/payment/data/impl/payment_repo_impl.dart';
import 'package:swipe/modules/payment/data/model/stripe_model.dart';
import 'package:swipe/modules/payment/data/model/therapist_wallet.dart';
import 'package:swipe/modules/payment/domain/state/payment_state.dart';
import 'package:swipe/modules/payment/domain/state/payment_type_enum.dart';

/// Provider
final paymentViewModelProvider =
    NotifierProvider<PaymentViewModel, PaymentViewState>(
  PaymentViewModel.new,
);

/// View-model
class PaymentViewModel extends Notifier<PaymentViewState> {
  PaymentRepositoryImpl get _repo => ref.read(paymentRepoProvider);

  @override
  PaymentViewState build() {
    return PaymentViewState();
  }

  /// ----------------------------------------------------------------------------
  /// UI Helpers
  /// ----------------------------------------------------------------------------
  void clearMessages() {
    state = state.copyWith(
      errorMessage: null,
      successMessage: null,
    );
  }

  void showLoadingSheet(String title, String subtitle) {
    HelperFunctions.openBottomSheetLoader(title, subtitle);
  }

  void showMessageDialog(String? message) {
    final displayMessage = message ?? "Operation failed, try again.";
    state = state.copyWith(errorMessage: displayMessage);
    ToastNotification.showSimpleNotification(title: displayMessage);
  }

  void _setLoaders(PaymentViewState newState) => state = newState;

  void _logEvent(String name) {
    AppAnalytics.logEvent(
      name: name,
      parameters: {'status': 'success'},
    );
  }

  /// ----------------------------------------------------------------------------
  /// Get Wallet
  /// ----------------------------------------------------------------------------
  Future<void> getWallet() async {
    _setLoaders(state.copyWith(isFetchingWallet: true));
    try {
      final res = await _repo.getWallet();
      if (res.isSuccessful) {
        final parsed =
            TherapistWalletRes.fromJson(res.data as Map<String, dynamic>);

        state = state.copyWith(
          walletData: parsed,
        );
        _logEvent('getWallet');
      } else {
        state = state.copyWith(
          errorMessage: res.message ?? 'Wallet fetch failed',
        );
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'getWallet',
        errorCode: 'Wallet Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingWallet: false));
    }
  }

  // ---------------------------------------------------------------------------
  // Trigger PaymentIntent
  // ---------------------------------------------------------------------------
  Future<StripeModelRes?> paymentTrigger({
    required String type,
    required String amount,
    required String currency,
    required String receiverId,
    required String productId,
  }) async {
    state = state.copyWith(isTriggeringPayment: true, isSuccess: false);

    try {
      final parsed =
          double.tryParse(amount.replaceAll(RegExp(r"[^0-9.]"), "")) ?? 0.0;

      final body = {
        "amount": (parsed * 100).round(),
        "currency": currency,
        "payment_method_types[]": "card",
      };

      final res = await _repo.paymentTrigger(body: body);

      if (!res.isSuccessful) {
        state = state.copyWith(
            errorMessage: res.message ?? "Payment trigger failed");
        return null;
      }

      final intent = StripeModelRes.fromJson(res.data);

      state = state.copyWith(stripeModelResp: intent);

      return intent;
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s, reason: "paymentTrigger");
      return null;
    } finally {
      state = state.copyWith(isTriggeringPayment: false);
    }
  }

  // ---------------------------------------------------------------------------
  // NATIVE PAY FLOW (Google Pay / Apple Pay)
  // ---------------------------------------------------------------------------
  Future<void> initGooglePayPayment({
    required String type,
    required String amount,
    required String currency,
    required String receiverId,
    required String productId,
  }) async {
    await _processNativePayment(
      provider: PayProvider.google_pay,
      assetPath: 'gpay.json',
      type: type,
      amount: amount,
      currency: currency,
      receiverId: receiverId,
      productId: productId,
    );
  }

  Future<void> initApplePayPayment({
    required String type,
    required String amount,
    required String currency,
    required String receiverId,
    required String productId,
  }) async {
    await _processNativePayment(
      provider: PayProvider.apple_pay,
      assetPath: 'applepay.json',
      type: type,
      amount: amount,
      currency: currency,
      receiverId: receiverId,
      productId: productId,
    );
  }

  Future<void> confirmNativePayment({
    required Map<String, dynamic> paymentResult,
    required PayProvider provider,
    required String type,
    required String amount,
    required String currency,
    required String receiverId,
    required String productId,
  }) async {
    state = state.copyWith(isTriggeringPayment: true, isSuccess: false);
    try {
      // 1️⃣ Get PaymentIntent from backend
      final intent = await paymentTrigger(
        type: type,
        amount: amount,
        currency: currency,
        receiverId: receiverId,
        productId: productId,
      );

      if (intent == null || intent.clientSecret == null) {
        showMessageDialog("Unable to initialize payment.");
        state = state.copyWith(isTriggeringPayment: false);
        return;
      }

      final clientSecret = intent.clientSecret!;

      // 2️⃣ Extract Token
      String? token;
      try {
        if (provider == PayProvider.google_pay) {
          final tokenizationData =
              paymentResult['paymentMethodData']?['tokenizationData'];
          final rawToken = tokenizationData?['token'];
          if (rawToken == null) throw Exception("Google Pay token missing");
          final decoded = jsonDecode(rawToken) as Map<String, dynamic>;
          token = decoded['id'];
        } else {
          // Apple Pay (with Stripe Gateway)
          final appleToken = paymentResult['token'];
          if (appleToken is String) {
            final decoded = jsonDecode(appleToken) as Map<String, dynamic>;
            token = decoded['id'];
          } else if (appleToken is Map) {
            token = appleToken['paymentData'];
          }
        }
      } catch (e) {
        throw Exception("Stripe token extraction failed: $e");
      }

      if (token == null) throw Exception("Payment token extraction failed");

      // 3️⃣ Confirm with Stripe
      await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: PaymentMethodParams.cardFromToken(
          paymentMethodData: PaymentMethodDataCardFromToken(token: token),
        ),
      );

      // 4️⃣ Notify backend
      await stripePayment(
        payerId: HiveStorage.userId ?? '',
        receiverId: receiverId,
        productId: productId,
        amount: amount,
        currency: currency,
        stripeId: intent.id ?? '',
        stripeTimestamp: intent.created?.toInt() ?? 0,
        liveMode: intent.livemode ?? false,
        type: type,
        status: StripePaymentStatus.successful,
        paymentMethod:
            provider == PayProvider.google_pay ? "GOOGLE_PAY" : "APPLE_PAY",
      );

      state = state.copyWith(isSuccess: true, isTriggeringPayment: false);
      ToastNotification.showSimpleNotification(title: "Payment Successful");
    } catch (e, s) {
      LoggerService.logError(
          error: e, stackTrace: s, reason: "ConfirmNativePay");
      state = state.copyWith(isTriggeringPayment: false);
      if (!e.toString().contains("Canceled") &&
          !e.toString().contains("cancelled")) {
        showMessageDialog("Payment failed: $e");
      }
    }
  }

  Future<void> _processNativePayment({
    required PayProvider provider,
    required String assetPath,
    required String type,
    required String amount,
    required String currency,
    required String receiverId,
    required String productId,
  }) async {
    try {
      // 1️⃣ Get PaymentIntent from backend
      final intent = await paymentTrigger(
        type: type,
        amount: amount,
        currency: currency,
        receiverId: receiverId,
        productId: productId,
      );

      if (intent == null || intent.clientSecret == null) {
        showMessageDialog("Unable to initialize payment.");
        return;
      }

      final clientSecret = intent.clientSecret!;

      // 2️⃣ Launch Native Pay sheet
      // final config = await PaymentConfiguration.fromAsset(assetPath);
      // final payClient = Pay({provider: config});

      // payClient.showPaymentSelector(provider, []);

      // // Initialize event stream BEFORE calling showPaymentSelector
      // if (!await payClient.userCanPay(provider)) {
      //   showMessageDialog("Payment provider is not available");
      //   return;
      // }

      // final Map<String, dynamic> paymentResult =
      //     await payClient.showPaymentSelector(
      //   provider,
      //   [
      //     PaymentItem(
      //       amount: amount,
      //       label: 'Payment',
      //       status: PaymentItemStatus.final_price,
      //     ),
      //   ],
      // );

      // // 3️⃣ Extract Token & Confirm Stripe Intent
      // String? token;
      // if (provider == PayProvider.google_pay) {
      //   final result = await paymentResult;
      //   final tokenStr =
      //       paymentResult['paymentMethodData']['tokenizationData']['token'];
      //   final tokenJson = Map<String, dynamic>.from(jsonDecode(tokenStr));
      //   token = tokenJson['id'];
      // } else {
      //   // Apple Pay
      //   token = paymentResult['token']['paymentData'];
      // }

      // if (token == null) throw Exception("Could not retrieve payment token");

      final config = await PaymentConfiguration.fromAsset(assetPath);

      // Create Pay instance correctly
      final pay = Pay({
        provider: config,
      });

      // 2️⃣ Call the selector (STATIC method)
      final List<PaymentItem> paymentItems = [
        PaymentItem(
          label: type == PaymentType.therapist.value
              ? 'Therapy Session'
              : 'Event Pass',
          amount: amount,
          status: PaymentItemStatus.final_price,
        ),
      ];
      final paymentResult = pay.showPaymentSelector(
        provider,
        paymentItems,
      );
      // 3️⃣ Extract Token & Confirm Stripe Intent
      String? token;

      if (provider == PayProvider.google_pay) {
        // GOOGLE PAY TOKEN EXTRACTION
        try {
          final result = await paymentResult;
          final tokenizationData =
              result['paymentMethodData']?['tokenizationData'];

          final rawToken = tokenizationData?['token'];

          if (rawToken == null) throw Exception("Google Pay token missing");

          final decoded = jsonDecode(rawToken) as Map<String, dynamic>;

          token = decoded['id']; // Stripe token ID
        } catch (e) {
          throw Exception("Failed to parse Google Pay token: $e");
        }
      } else {
        // APPLE PAY TOKEN EXTRACTION
        try {
          final result = await paymentResult;
          final appleToken = result['token'];
          if (appleToken is String) {
            final decoded = jsonDecode(appleToken) as Map<String, dynamic>;
            token = decoded['id'];
          } else if (appleToken is Map) {
            token = appleToken['paymentData'];
          }

          if (token == null) {
            throw Exception("Apple Pay token missing");
          }
        } catch (e) {
          throw Exception("Failed to parse Apple Pay token: $e");
        }
      }

      if (token == null) {
        throw Exception("Payment token extraction failed");
      }

      await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: clientSecret,
        data: PaymentMethodParams.cardFromToken(
          paymentMethodData: PaymentMethodDataCardFromToken(token: token),
        ),
      );
      // 4️⃣ Notify backend of success
      await stripePayment(
        payerId: HiveStorage.userId ?? '',
        receiverId: receiverId,
        productId: productId,
        amount: amount,
        currency: currency,
        stripeId: intent.id ?? '',
        stripeTimestamp: intent.created?.toInt() ?? 0,
        liveMode: intent.livemode ?? false,
        type: type,
        status: StripePaymentStatus.successful,
        paymentMethod:
            provider == PayProvider.google_pay ? "GOOGLE_PAY" : "APPLE_PAY",
      );

      state = state.copyWith(isSuccess: true);
      ToastNotification.showSimpleNotification(title: "Payment Successful");
    } catch (e, s) {
      final providerName =
          provider == PayProvider.google_pay ? "GooglePay" : "ApplePay";
      LoggerService.logError(error: e, stackTrace: s, reason: providerName);

      // Don't show generic error if user cancelled
      if (e.toString().contains("Canceled") ||
          e.toString().contains("cancelled")) {
        return;
      }
      showMessageDialog("$providerName payment failed.");
    }
  }

  // ---------------------------------------------------------------------------
  // Stripe Payment → Backend Logging
  // ---------------------------------------------------------------------------

  Future<void> stripePayment({
    required String payerId,
    required String receiverId,
    required String productId,
    required String amount,
    required String currency,
    required String stripeId,
    required int stripeTimestamp,
    required bool liveMode,
    required String type,
    required StripePaymentStatus status,
    required String paymentMethod,
  }) async {
    state = state.copyWith(isNudgingStripeBE: true);

    try {
      final parsed =
          double.tryParse(amount.replaceAll(RegExp(r"[^0-9.]"), "")) ?? 0.0;
      final finalAmount = (parsed * 100).round();

      final body = {
        "payerId": payerId,
        "receiverId": receiverId,
        "productId": productId,
        "amount": finalAmount,
        "currency": currency,
        "stripeId": stripeId,
        "stripeTimestamp": stripeTimestamp,
        "liveMode": liveMode,
        "type": type,
        "status": status.backendStatus,
        "paymentMethod": paymentMethod,
      };

      final res = await _repo.stripePayment(body: body);

      if (res.isSuccessful) {
        state = state.copyWith(
          successMessage: "Payment Successful",
        );
        getWallet();
      } else {
        state = state.copyWith(
          errorMessage: res.message ?? "Stripe payment failed",
        );
      }
    } catch (e, s) {
      LoggerService.logError(error: e, stackTrace: s, reason: "stripePayment");
    } finally {
      state = state.copyWith(isNudgingStripeBE: false);
    }
  }

  Future<void> initPaymentSheet({
    required String type,
    required String amount,
    required String currency,
    required String merchantName,
    required String receiverId,
    required String productId,
  }) async {
    try {
      _setLoaders(state.copyWith(isStripePaying: true, isSuccess: false));

      // 🔹 1️⃣ Trigger payment creation from backend
      final paymentIntent = await paymentTrigger(
        type: type,
        amount: amount,
        currency: currency,
        receiverId: receiverId,
        productId: productId,
      );

      // 🧠 2️⃣ Check success
      if (paymentIntent == null || paymentIntent.clientSecret == null) {
        log.d(
            '❌ Payment trigger failed or clientSecret missing — skipping initPaymentSheet');
        showMessageDialog(
            'Payment could not be initialized. Please try again.');
        return;
      }

      final clientSecret = paymentIntent.clientSecret!;
      log.d('✅ Received clientSecret: $clientSecret');

      // 🔹 3️⃣ Initialize Stripe PaymentSheet (only after success)
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: merchantName,
          style: ThemeMode.light,

          // ✅ Enable Apple Pay & Google Pay
          applePay: const PaymentSheetApplePay(
            merchantCountryCode: 'GB',
          ),
          googlePay: const PaymentSheetGooglePay(
            merchantCountryCode: 'US',
            testEnv: true, // ⚡ set to false in production
          ),
        ),
      );

      log.d('✅ Stripe Payment Sheet initialized successfully');
      await presentPaymentSheet();

      // 🔹 4️⃣ On success, record in backend
      await stripePayment(
        payerId: HiveStorage.userId ?? '',
        receiverId: receiverId,
        productId: productId,
        amount: amount,
        currency: currency,
        stripeId: paymentIntent.id ?? '',
        stripeTimestamp: paymentIntent.created?.toInt() ?? 0,
        liveMode: paymentIntent.livemode ?? false,
        type: type,
        status: StripePaymentStatus.successful,
        paymentMethod: "STRIPE_CARD",
      );

      state = state.copyWith(isSuccess: true);
      ToastNotification.showSimpleNotification(title: "Payment Successful");
    } catch (e, s) {
      // Don't log error if user cancelled
      if (e.toString().contains("Canceled") ||
          e.toString().contains("cancelled")) {
        log.d('🚫 Payment cancelled by user');
        return;
      }
      log.d('❌ Error during payment process: $e');
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'initPaymentSheet',
        errorCode: 'StripePaymentError',
      );
      showMessageDialog('Payment failed or cancelled.');
    } finally {
      _setLoaders(state.copyWith(isStripePaying: false));
    }
  }

  Future<void> presentPaymentSheet() async {
    try {
      await Stripe.instance.presentPaymentSheet();

      log.d('✅ Payment sheet presented successfully');
    } catch (e) {
      log.d('❌ Error presenting payment sheet: $e');
      rethrow;
    }
  }

  Future<void> handleGooglePayResult({
    required dynamic paymentResult,
    required String cleanAmount,
    required String productId,
  }) async {
    await initGooglePayPayment(
      type: PaymentType.subscription.value,
      amount: cleanAmount,
      currency: "GBP",
      productId: productId,
      receiverId: ApiConstants.paymentReceiverId,
    );
  }

  Future<void> handleApplePayResult({
    required dynamic paymentResult,
    required String cleanAmount,
    required String productId,
  }) async {
    await initApplePayPayment(
      type: PaymentType.subscription.value,
      amount: cleanAmount,
      currency: "GBP",
      productId: productId,
      receiverId: ApiConstants.paymentReceiverId,
    );
  }
}
