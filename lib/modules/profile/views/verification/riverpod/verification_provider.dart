import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';

final verificationProvider = StateNotifierProvider((ref) {
  final uiHandler = ref.read(authenticationUIHandlerProvider);
  return VerificationNotifier(ref, uiHandler);
});

class VerificationNotifier extends StateNotifier {
  final Ref ref;
  final UIHandler uiHandler;
  VerificationNotifier(this.ref, this.uiHandler) : super(null);

  Future<void> uploadSelfie(BuildContext context) async {
    HelperFunctions.openBottomSheetLoader(
      "Verifying ",
      "Please hold no while we verify your number",
    );
    await Future.delayed(const Duration(seconds: 3));
    Get.back();
    HelperFunctions.openBottomSheetHandShake(
      "Verified successfully",
      "Your phone number has been verified, you can now proceed to reset up your password",
      buttonText: "Continue",
      height: 450,
      onTapped: () {
        Get.toNamed(
          Routes.idVerificationIntroScreen,
        );
      },
    );
  }
}
