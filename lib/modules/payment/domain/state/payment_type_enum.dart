/// Your app’s payment type
enum PaymentType {
  subscription,
  events,
  therapist;

  static PaymentType fromString(String value) {
    switch (value.toLowerCase()) {
      case 'subscription':
        return PaymentType.subscription;
      case 'events':
        return PaymentType.events;
      case 'therapist':
        return PaymentType.therapist;
      default:
        throw ArgumentError(
          "Invalid enum value for PaymentType. Expected 'Subscription' | 'Events' | 'Therapist', got '$value'",
        );
    }
  }

  String get value {
    switch (this) {
      case PaymentType.subscription:
        return "Subscription";
      case PaymentType.events:
        return "Events";
      case PaymentType.therapist:
        return "Therapist";
    }
  }
}

/// Stripe PaymentIntent status
enum StripePaymentStatus {
  requiresPaymentMethod,
  requiresConfirmation,
  requiresAction,
  processing,
  succeeded,
  successful,
  canceled,
  failed;

  static StripePaymentStatus fromString(String value) {
    switch (value.toLowerCase()) {
      case 'requires_payment_method':
      case 'requirespaymentmethod':
        return StripePaymentStatus.requiresPaymentMethod;
      case 'requires_confirmation':
      case 'requiresconfirmation':
        return StripePaymentStatus.requiresConfirmation;
      case 'requires_action':
      case 'requiresaction':
        return StripePaymentStatus.requiresAction;
      case 'processing':
        return StripePaymentStatus.processing;
      case 'succeeded':
        return StripePaymentStatus.succeeded;
      case 'successful':
        return StripePaymentStatus.successful;
      case 'failed':
        return StripePaymentStatus.failed;
      case 'canceled':
        return StripePaymentStatus.canceled;
      default:
        throw ArgumentError(
          "Invalid enum value for StripePaymentStatus: $value",
        );
    }
  }

  String get value {
    switch (this) {
      case StripePaymentStatus.requiresPaymentMethod:
        return "requires_payment_method";
      case StripePaymentStatus.requiresConfirmation:
        return "requires_confirmation";
      case StripePaymentStatus.requiresAction:
        return "requires_action";
      case StripePaymentStatus.processing:
        return "processing";
      case StripePaymentStatus.succeeded:
        return "succeeded";
      case StripePaymentStatus.successful:
        return "successful";
      case StripePaymentStatus.failed:
        return "failed";
      case StripePaymentStatus.canceled:
        return "canceled";
    }
  }

  /// ✅ Converts Stripe status → backend transaction status
  String get backendStatus {
    switch (this) {
      case StripePaymentStatus.succeeded:
      case StripePaymentStatus.successful:
        return "Successful";
      case StripePaymentStatus.processing:
      case StripePaymentStatus.requiresConfirmation:
      case StripePaymentStatus.requiresAction:
      case StripePaymentStatus.requiresPaymentMethod:
        return "Pending";
      case StripePaymentStatus.failed:
      case StripePaymentStatus.canceled:
        return "Failed";
    }
  }
}

enum CurrencyEnum {
  usd("USD", "\$"),
  eur("EUR", "€"),
  gbp("GBP", "£"),
  cad("CAD", "C\$");

  final String code;
  final String symbol;

  const CurrencyEnum(this.code, this.symbol);

  @override
  String toString() => code;

  static CurrencyEnum fromCode(String code) {
    return CurrencyEnum.values.firstWhere(
      (c) => c.code.toUpperCase() == code.toUpperCase(),
      orElse: () => CurrencyEnum.usd,
    );
  }
}
