// onboarding_notification_update_provider.dart
import 'dart:io';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/firebase_init.dart';
import 'package:swipe/modules/profile/model/notification_req.dart';
import 'package:swipe/modules/profile/model/notification_settings_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

/// Sync only the userId on first-run (and prime the FCM token in Hive).
final onboardingNotificationUpdateProvider =
    FutureProvider.autoDispose<void>((ref) async {
  final userId = HiveStorage.userId;
  if (userId == null || userId.toString().isEmpty) {
    LoggerService.logError(
      error: 'Missing userId',
      stackTrace: StackTrace.current,
      reason: 'onboardingNotificationUpdateProvider',
      errorCode: 'USER_ID_MISSING',
    );
    return;
  }

  // Ensure the token is fetched & cached in Hive
  await NotificationsController().getToken();
  final token = HiveStorage.fcmToken;

  final vm = ref.read(profileViewModelProvider.notifier);

  // Build request (debug/logging only)
  final request = NotificationPatchRequest.fromInfo(
    userId: userId,
    token: token,
    platform: Platform.isIOS ? DevicePlatform.iOS : DevicePlatform.android,
    deviceId: HiveStorage.deviceId,
    deviceName: HiveStorage.deviceName,
    appVersion: HiveStorage.appVersion,
    info: NotificationInfo(),
  );

  // Patch userId first
  await vm.patchNotification(
    notificationInfo: NotificationInfo(),
    scope: PatchScope.userIdOnly,
  );

  // Then patch token if available
  if (token.isNotEmpty) {
    await vm.patchNotification(
      notificationInfo: NotificationInfo(),
      scope: PatchScope.fcmTokenOnly,
    );
  }

  log.d('✅ Onboarding notification sync complete: ${request.toRawJson()}');
});

/// Keep the backend token in sync (call when token rotates)
final updateFCMTokenProvider = FutureProvider.autoDispose<void>((ref) async {
  final userId = HiveStorage.userId;
  if (userId == null || userId.toString().isEmpty) {
    LoggerService.logError(
      error: 'Missing userId',
      stackTrace: StackTrace.current,
      reason: 'updateFCMTokenProvider',
      errorCode: 'USER_ID_MISSING',
    );
    return;
  }

  // Refresh token from Firebase and cache in Hive
  await NotificationsController().getToken();
  final token = HiveStorage.fcmToken;

  if (token.isEmpty) {
    LoggerService.logError(
      error: 'FCM token empty after refresh',
      stackTrace: StackTrace.current,
      reason: 'updateFCMTokenProvider',
      errorCode: 'FCM_TOKEN_EMPTY',
    );
    return;
  }

  final vm = ref.read(profileViewModelProvider.notifier);

  // Build request (debug/logging)
  final request = NotificationPatchRequest.fromInfo(
    userId: userId,
    token: token,
    platform: Platform.isIOS ? DevicePlatform.iOS : DevicePlatform.android,
    deviceId: HiveStorage.deviceId,
    deviceName: HiveStorage.deviceName,
    appVersion: HiveStorage.appVersion,
    info: NotificationInfo(),
  );

  await vm.patchNotification(
    notificationInfo: NotificationInfo(),
    scope: PatchScope.fcmTokenOnly,
  );

  log.d('✅ FCM token sync complete: ${request.toRawJson()}');
});
// // onboarding_notification_update.dart
// import 'dart:io';

// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/cores/others/local_storage.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/firebase_init.dart';
// import 'package:swipe/modules/profile/model/notification_req.dart';
// import 'package:swipe/modules/profile/model/notification_settings_model.dart';
// import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

// /// Sync only the userId on first-run (and prime the FCM token in Hive).
// final onboardingNotificationUpdateProvider = FutureProvider<void>((ref) async {
//   final userId = HiveStorage.userId;
//   if (userId == null || userId.toString().isEmpty) {
//     LoggerService.logError(
//       error: 'Missing userId',
//       stackTrace: StackTrace.current,
//       reason: 'onboardingNotificationUpdateProvider',
//       errorCode: 'USER_ID_MISSING',
//     );
//     return;
//   }

//   // Ensure the token is fetched & cached in Hive
//   await NotificationsController().getToken();
//   final token = HiveStorage.fcmToken;

//   final vm = ref.read(profileViewModelProvider.notifier);

//   // Build request just for debug/logging
//   final request = NotificationPatchRequest.fromInfo(
//     userId: userId,
//     token: token,
//     platform: Platform.isIOS ? DevicePlatform.iOS : DevicePlatform.android,
//     deviceId: HiveStorage.deviceId,
//     deviceName: HiveStorage.deviceName,
//     appVersion: HiveStorage.appVersion,
//     info: NotificationInfo(),
//   );

//   // Patch only the userId
//   await vm.patchNotification(
//     notificationInfo: NotificationInfo(),
//     scope: PatchScope.userIdOnly,
//   );

//   // If token exists, patch token only
//   if (token.isNotEmpty) {
//     await vm.patchNotification(
//       notificationInfo: NotificationInfo(),
//       scope: PatchScope.fcmTokenOnly,
//     );
//   }

//   log.d('onboarding notification sync complete: ${request.toRawJson()}');
// });

// /// Keep the backend token in sync (call when you suspect token rotated)
// final updateFCMTokenProvider = FutureProvider<void>((ref) async {
//   final userId = HiveStorage.userId;
//   if (userId == null || userId.toString().isEmpty) {
//     LoggerService.logError(
//       error: 'Missing userId',
//       stackTrace: StackTrace.current,
//       reason: 'updateFCMTokenProvider',
//       errorCode: 'USER_ID_MISSING',
//     );
//     return;
//   }

//   // Refresh token from Firebase and cache in Hive
//   await NotificationsController().getToken();
//   final token = HiveStorage.fcmToken;

//   if (token.isEmpty) {
//     LoggerService.logError(
//       error: 'FCM token empty after refresh',
//       stackTrace: StackTrace.current,
//       reason: 'updateFCMTokenProvider',
//       errorCode: 'FCM_TOKEN_EMPTY',
//     );
//     return;
//   }

//   final vm = ref.read(profileViewModelProvider.notifier);

//   // Build request just for debug/logging
//   final request = NotificationPatchRequest.fromInfo(
//     userId: userId,
//     token: token,
//     platform: Platform.isIOS ? DevicePlatform.iOS : DevicePlatform.android,
//     deviceId: HiveStorage.deviceId,
//     deviceName: HiveStorage.deviceName,
//     appVersion: HiveStorage.appVersion,
//     info: NotificationInfo(),
//   );

//   await vm.patchNotification(
//     notificationInfo: NotificationInfo(),
//     scope: PatchScope.fcmTokenOnly,
//   );

//   log.d('fcm token sync complete: ${request.toRawJson()}');
// });
