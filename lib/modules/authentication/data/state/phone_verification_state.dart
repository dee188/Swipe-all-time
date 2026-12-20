import 'package:swipe/core/widget/phone_number_formatter/src/utils/phone_number.dart';

class PhoneVerifyState {
  final bool isNumberVerified;
  final PhoneNumber? phoneInfo;
  final String? passwordValid;

  PhoneVerifyState({
    required this.isNumberVerified,
    required this.phoneInfo,
    required this.passwordValid,
  });

  PhoneVerifyState copyWith({
    bool? isNumberVerified,
    String? passwordValid,
    PhoneNumber? phoneInfo,
  }) {
    return PhoneVerifyState(
      isNumberVerified: isNumberVerified ?? this.isNumberVerified,
      phoneInfo: phoneInfo ?? this.phoneInfo,
      passwordValid: passwordValid ?? this.passwordValid,
    );
  }
}
