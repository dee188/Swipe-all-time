// ignore_for_file: unused_result

import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/local_data/local_data_exporter.dart';

import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/start_up_provider.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/phone_number_formatter/intl_phone_number_input.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/firebase_init.dart';
import 'package:swipe/main.dart';
import 'package:swipe/modules/authentication/data/state/phone_verification_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/authentication/domain/view_model/social_links_provider.dart';
import 'package:swipe/modules/authentication/views/widgets/pre_lauch_dialog.dart';
import 'package:swipe/modules/chat/domain/chat_provider.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/home/data/view_model/home_view_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/account_main/data/get_requests/providers/settings_get_preference_provider.dart';

import 'phone_verification_service.dart';

final phoneVerificationProvider =
    StateNotifierProvider<PhoneVerificationNotifier, PhoneVerifyState>(
  (ref) {
    final authUIHandler = ref.read(authenticationUIHandlerProvider);
    final service = PhoneVerificationService(authUIHandler);
    return PhoneVerificationNotifier(ref, service, authUIHandler);
  },
);

class PhoneVerificationNotifier extends StateNotifier<PhoneVerifyState> {
  final PhoneVerificationService verificationService;
  Ref ref;
  UIHandler uiHandler;

  PhoneVerificationNotifier(this.ref, this.verificationService, this.uiHandler)
      : super(
          PhoneVerifyState(
            isNumberVerified: true,
            phoneInfo: null,
            passwordValid: null,
          ),
        );
  void updateNumberValidation(bool haveError, PhoneNumber info) {
    state = state.copyWith(
      isNumberVerified: !haveError,
      phoneInfo: info,
    );
  }

  void validatePassword(String password) {
    String errorMessage = verificationService.validatePassword(
      password,
    );
    state = state.copyWith(
      passwordValid: errorMessage,
    );
  }

  void validateEmail(String emailValue) {
    String errorMessage = verificationService.validateEmail(
      emailValue,
    );
    state = state.copyWith(
      passwordValid: errorMessage,
    );
  }

  void setUserLocation() {
    verificationService.setUserLocation();
  }

  void requestLocationPermissionOnly() {
    verificationService.requestLocationPermissionOnly();
  }

  void setupNotification() {
    verificationService.setupNotification();
  }

  Future<void> authenticateUser() async {
    final String? userId = HiveStorage.userId;
    final String token = HiveStorage.accessToken;
    final String fcmToken = HiveStorage.fcmToken;

    // Real flags:
    final bool isLoggedIn = HiveStorage.isLoggedIn; // persisted login state
    final bool hasSeenPreLaunchDialog =
        HiveStorage.hasSeenPreLaunchDialog ?? false;
    final bool isOnboarding =
        LocalDataHandler.fetchData(itemKey: LocalDataString.stillOnboarding) ??
            false;
    final String? lastOnboardingPath =
        LocalDataHandler.fetchData(itemKey: LocalDataString.lastOnboardingPath);

    log.d("UserId: $userId");
    log.d("AccessToken: $token");
    log.d("FcmToken: $fcmToken");
    log.d(
      """isLoggedIn: $isLoggedIn, 
        hasSeenPreLaunchDialog: $hasSeenPreLaunchDialog, 
        isOnboarding: $isOnboarding""",
    );

    // 1️⃣ Show pre-launch dialog ONLY on true first launch
    if (!hasSeenPreLaunchDialog) {
      log.i("🎯 First launch detected — showing PreLaunchDialogBox");
      await showCustomDialog(
        Get.context!,
        allowDismissal: false,
        child: PreLaunchDialogBox(
          onContinue: () async {
            Get.back();

            // Mark dialog as seen
            HiveStorage.hasSeenPreLaunchDialog = true;
            log.i("✅ Pre-launch dialog marked as seen");

            // Initialize app services
            await AppInitializer.initialize();
            configureFirebaseForIsolate();

            // Request permissions after dialog
            await _requestPermissions();

            // Continue with normal flow
            proceedAfterLaunch(
              isLoggedIn: isLoggedIn,
              userId: userId,
              isOnboarding: isOnboarding,
              lastOnboardingPath: lastOnboardingPath,
            );
          },
        ),
      );
      return;
    }

    // 2️⃣ For returning users, just proceed normally
    log.d("Returning user — proceeding to app");
    proceedAfterLaunch(
      isLoggedIn: isLoggedIn,
      userId: userId,
      isOnboarding: isOnboarding,
      lastOnboardingPath: lastOnboardingPath,
    );
  }

  /// Request all necessary permissions
  Future<void> _requestPermissions() async {
    try {
      log.d("📍 Requesting permissions...");

      // Request location permission ONLY (no UI)
      requestLocationPermissionOnly();

      // Request notification permission
      setupNotification();

      // Note: Camera and microphone permissions are requested
      // when needed during onboarding/profile setup

      log.i("✅ Permissions requested");
    } catch (e) {
      log.e("⚠️ Error requesting permissions: $e");
      // Don't block app flow if permissions fail
    }
  }

  void logout() {
    LocalDataHandler.eraseCache();
    HiveStorage.clearAllData();
    ref
        .read(appWriteNotifierProvider.notifier)
        .signOut(HiveStorage.sessionId.toString());
    ref.read(phoneVerificationProvider.notifier).invalidateProviders();
    Get.offAllNamed(Routes.splashScreen);
  }

  void invalidateProviders() {
    Future.microtask(() {
      Constants.genRef!.read(isRestarting.notifier).state = false;
      SwipeWrapper.restartApp(Get.context!);
    });
  }

  void refreshProviders() {
    Future.microtask(() {
      Constants.genRef!.refresh(profileViewModelProvider);
      Constants.genRef!.refresh(genChatProvider);
      Constants.genRef!.refresh(settingsPreferenceProvider);
      Constants.genRef!.refresh(socialLinksProvider);
      Constants.genRef!.refresh(serverEventsProvider);
      Constants.genRef!.refresh(homeFeedProvider);
      Constants.genRef!.refresh(phoneVerificationProvider);
    });
  }

  void proceedAfterLaunch({
    required bool isLoggedIn,
    required String? userId,
    required bool isOnboarding,
    required String? lastOnboardingPath,
  }) {
    // Not logged in
    if (!isLoggedIn || userId == null || userId.isEmpty) {
      Get.offAllNamed(Routes.introScreen);
      return;
    }

    // Still onboarding
    if (isOnboarding) {
      Get.offAllNamed(
        lastOnboardingPath ?? Routes.notificationSettingsScreen,
      );
      return;
    }

    // Fully onboarded
    Get.offAllNamed(Routes.dashboardScreen);

    // Trigger background startup data loading
    ref.read(startupDataProvider);
  }
}
