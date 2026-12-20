import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'phone_verify.dart';

class CanProceedNotifier extends Notifier<bool> {
  @override
  bool build() {
    return false;
  }

  Future<void> validate(String text) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final isVerified = ref.read(phoneVerificationProvider).isNumberVerified;
    state = text.isNotEmpty && isVerified;
  }
}

final canProceedProvider = NotifierProvider<CanProceedNotifier, bool>(
  (CanProceedNotifier.new),
);
