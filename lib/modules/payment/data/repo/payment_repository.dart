import 'package:swipe/cores/services/api_response.dart';

abstract class PaymentRepository {
  // ──────────────────────── AUTHENTICATION ──────────────────────────

  ///Get Wallet Balance
  Future<ApiResponse> getWallet();

  /// Stripe Payment Notifier for BE
  Future<ApiResponse> stripePayment({
    required Map<String, dynamic> body,
  });

  /// Stripe Payment Initiator
  Future<ApiResponse> paymentTrigger({
    required Map<String, dynamic> body,
  });
}
