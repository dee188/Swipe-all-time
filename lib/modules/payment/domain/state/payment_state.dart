import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/modules/payment/data/model/stripe_model.dart';
import 'package:swipe/modules/payment/data/model/therapist_wallet.dart';

class PaymentViewState {
  // ─── Loaders ────────────────────────────────────────────────────────────────
  final bool isFetchingWallet;
  final bool isStripePaying;
  final bool isNudgingStripeBE;
  final bool isTriggeringPayment;

  // ─── Strings ─────────────────────────────────────────────────────────────
  final String? successMessage;
  final String? errorMessage;
  final bool isSuccess;

  // ─── Data ───────────────────────────────────────────────────────────────────
  final StripeModelRes? stripeModelResp;
  final ResponseModel? responseModel;
  final TherapistWalletRes? walletData;

  PaymentViewState({
    this.isFetchingWallet = false,
    this.isStripePaying = false,
    this.isNudgingStripeBE = false,
    this.isTriggeringPayment = false,
    this.successMessage,
    this.errorMessage,
    this.isSuccess = false,
    this.stripeModelResp,
    this.responseModel,
    this.walletData,
  });

  PaymentViewState copyWith({
    bool? isFetchingWallet,
    bool? isStripePaying,
    bool? isNudgingStripeBE,
    bool? isTriggeringPayment,
    String? successMessage,
    String? errorMessage,
    bool? isSuccess,
    StripeModelRes? stripeModelResp,
    ResponseModel? responseModel,
    TherapistWalletRes? walletData,
  }) {
    return PaymentViewState(
      isFetchingWallet: isFetchingWallet ?? this.isFetchingWallet,
      isStripePaying: isStripePaying ?? this.isStripePaying,
      isNudgingStripeBE: isNudgingStripeBE ?? this.isNudgingStripeBE,
      isTriggeringPayment: isTriggeringPayment ?? this.isTriggeringPayment,
      successMessage: successMessage ?? this.successMessage,
      errorMessage: errorMessage ?? this.errorMessage,
      isSuccess: isSuccess ?? this.isSuccess,
      stripeModelResp: stripeModelResp ?? this.stripeModelResp,
      responseModel: responseModel ?? this.responseModel,
      walletData: walletData ?? this.walletData,
    );
  }
}
