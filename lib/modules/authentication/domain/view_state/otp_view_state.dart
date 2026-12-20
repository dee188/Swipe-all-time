import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/core/widget/phone_number_formatter/src/utils/phone_number.dart';

class PhoneVerificationState {
  // Phone verification
  final bool isNumberVerified;
  final PhoneNumber? phoneInfo;
  final String? passwordValid;

  // OTP handling
  final bool isSendingOtp;
  final bool otpSent;
  final String? serverMessage;
  final ErrorModel? error;

  const PhoneVerificationState({
    this.isNumberVerified = true,
    this.phoneInfo,
    this.passwordValid,
    this.isSendingOtp = false,
    this.otpSent = false,
    this.serverMessage,
    this.error,
  });

  PhoneVerificationState copyWith({
    bool? isNumberVerified,
    PhoneNumber? phoneInfo,
    String? passwordValid,
    bool? isSendingOtp,
    bool? otpSent,
    String? serverMessage,
    ErrorModel? error,
  }) {
    return PhoneVerificationState(
      isNumberVerified: isNumberVerified ?? this.isNumberVerified,
      phoneInfo: phoneInfo ?? this.phoneInfo,
      passwordValid: passwordValid ?? this.passwordValid,
      isSendingOtp: isSendingOtp ?? this.isSendingOtp,
      otpSent: otpSent ?? this.otpSent,
      serverMessage: serverMessage ?? this.serverMessage,
      error: error ?? this.error,
    );
  }
}
