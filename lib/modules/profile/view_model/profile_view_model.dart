import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' as getx;
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/app_analytics.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/model/profile/pref_req.dart';
import 'package:swipe/model/profile/preference_model_res.dart';
import 'package:swipe/model/profile/settings_model_res.dart';
import 'package:swipe/model/profile/user_profile_res.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/phone_verify.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/profile/data/impl/profile_repo_impl.dart';
import 'package:swipe/modules/profile/data/state/profile_state.dart';
import 'package:swipe/modules/profile/model/audio_model.dart';
import 'package:swipe/modules/profile/model/notification_req.dart';
import 'package:swipe/modules/profile/model/notification_settings_model.dart';
import 'package:swipe/modules/profile/model/plans_model_res.dart';
import 'package:swipe/modules/profile/views/widgets/image_dialog_box.dart';
import 'package:swipe/modules/profile/views/widgets/prompt_dialog_box.dart';

/// Provider
final profileViewModelProvider =
    NotifierProvider<ProfileViewModel, ProfileViewState>(ProfileViewModel.new);

/// View-model
class ProfileViewModel extends Notifier<ProfileViewState> {
  late final UIHandler uiHandler;

  @override
  ProfileViewState build() {
    uiHandler = ref.read(authenticationUIHandlerProvider);
    return ProfileViewState();
  }

  ProfileRepositoryImpl get _repo => ref.read(profileRepoProvider);

  /// ----------------------------------------------------------------------------
  /// UI Helpers
  /// ----------------------------------------------------------------------------

  void clearErrorMessage() {
    state = state.copyWith(errorMessage: null);
  }

  void showLoadingSheet(String title, String subtitle) {
    HelperFunctions.openBottomSheetLoader(title, subtitle);
  }

  void showMessageDialog(String? message) {
    final displayMessage = message ?? "Operation failed, try again.";
    state = state.copyWith(errorMessage: displayMessage);
    ToastNotification.showSimpleNotification(
      title: displayMessage,
    );
  }

  void showNewCustomDialog(BuildContext context, String? message) {
    final displayMessage = message ?? "Operation failed, try again.";
    state = state.copyWith(errorMessage: displayMessage);
    ToastNotification.showSimpleNotification(
      title: displayMessage,
    );
  }

  void showActionDialog({
    required String title,
    required String message,
    required String buttonText,
    required VoidCallback onActionPressed,
  }) {
    HelperFunctions.openBottomSheetHandShake(
      title,
      message,
      buttonText: buttonText,
      onTapped: onActionPressed,
    );
  }

  void _setLoaders(ProfileViewState newState) => state = newState;

  void _logEvent(String name) {
    AppAnalytics.logEvent(
      name: name,
      parameters: {'status': 'success'},
    );
  }

  void loadingBottomSHeet(
    ProfileViewState newState,
    String title,
    String subtitle,
  ) {
    HelperFunctions.openBottomSheetLoader(
      title,
      subtitle,
    );
  }

  Future<void> toggleAndSync(NotificationInfo delta) async {
    _optimisticallyUpdateLocal(delta);
    try {
      await patchNotification(notificationInfo: delta);
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'toggleAndSync:patch',
        errorCode: 'Patch Notification Error',
      );
    } finally {
      // Always pull the API version so we end up with server truth
      await fetchNotifications();
    }
  }

  void _optimisticallyUpdateLocal(NotificationInfo info) {
    final current = state.notificationSettingsModel;
    if (current == null) return;

    final existing = (current.data?.isNotEmpty ?? false)
        ? current.data!.first
        : NotificationInfo(
            turnOnAllNotifications: false,
            turnOffAllNotifications: false,
            eventNotifications: false,
            chatNotifications: false,
            matchNotifications: false,
            likesNotifications: false,
            specialOfferNotifications: false,
            appUpdateNotifications: false,
          );

    // Merge the partial `info` into `existing`
    final merged = NotificationInfo(
      turnOnAllNotifications:
          info.turnOnAllNotifications ?? existing.turnOnAllNotifications,
      turnOffAllNotifications:
          info.turnOffAllNotifications ?? existing.turnOffAllNotifications,
      eventNotifications:
          info.eventNotifications ?? existing.eventNotifications,
      chatNotifications: info.chatNotifications ?? existing.chatNotifications,
      matchNotifications:
          info.matchNotifications ?? existing.matchNotifications,
      likesNotifications:
          info.likesNotifications ?? existing.likesNotifications,
      specialOfferNotifications:
          info.specialOfferNotifications ?? existing.specialOfferNotifications,
      appUpdateNotifications:
          info.appUpdateNotifications ?? existing.appUpdateNotifications,
    );

    state = state.copyWith(
      notificationSettingsModel:
          current.copyWith(data: [merged, ...(current.data ?? []).skip(1)]),
    );
  }

  /// ----------------------------------------------------------------------------
  /// Navigation
  /// ----------------------------------------------------------------------------

  void goBack() => getx.Get.back();

  void closeModal(int numberOfScreens) => getx.Get.close(numberOfScreens);

  void navigateToNamedPage(String page) => getx.Get.toNamed(page);

  void navigateOffNamedPage(String page) => getx.Get.offNamed(page);

  void navigateToDashboard() {
    getx.Get.offNamedUntil(
      Routes.dashboardScreen,
      ModalRoute.withName(Routes.introScreen),
    );
  }

  /// ----------------------------------------------------------------------------
  /// SETTINGS
  /// ----------------------------------------------------------------------------

  Future<void> fetchSettings() async {
    _setLoaders(state.copyWith(isFetchingSettings: true));
    try {
      final queryParameter = {
        'userId': HiveStorage.userId,
      };
      final res = await _repo.fetchSettings(queryParameter: queryParameter);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            SettingsModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(settingsModel: parsed);
        _logEvent('fetchSettings');
      } else {
        log.d(res.message ?? 'Unable to fetch settings');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchSettings',
        errorCode: 'Fetch Settings Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingSettings: false));
    }
  }

  Future<void> updateSettings({
    bool? hideGoals,
    bool? pauseProfile,
    bool? onlyVerifiedMatch,
  }) async {
    _setLoaders(state.copyWith(isUpdatingSettings: true));
    try {
      final body = {
        "userId": HiveStorage.userId,
        "hideGoals": hideGoals,
        "pauseProfile": pauseProfile,
        "onlyVerifiedMatch": onlyVerifiedMatch,
      };
      final res = await _repo.updateSettings(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _logEvent('updateSettings');
      } else {
        log.d(res.message ?? 'Update settings failed');
        showMessageDialog(res.message ?? 'Unable to update settings');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'updateSettings',
        errorCode: 'Update Settings Error',
      );
    } finally {
      _setLoaders(state.copyWith(isUpdatingSettings: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  PROFILE
  /// ----------------------------------------------------------------------------
  Future<void> fetchProfile() async {
    _setLoaders(state.copyWith(isFetchingProfile: true));
    try {
      final queryParameter = {
        'userId': HiveStorage.userId,
      };
      final res = await _repo.fetchProfile(queryParameter: queryParameter);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            UserProfileModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(userProfileModel: parsed);
        _logEvent('fetchProfile');
        // fetchSettings();
        // fetchPreferences();
        // fetchNotifications();
      } else {
        log.d(res.message ?? 'Profile fetch failed');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchProfile',
        errorCode: 'Fetch Profile Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingProfile: false));
    }
  }

  Future<bool> fetchOtherProfile({required String userId}) async {
    _setLoaders(state.copyWith(
      isFetchingOtherProfile: true,
      userProfileModel: null,
      profileDetails: null,
      otherProfileDetails: null,
      preferenceModel: null,
      settingsModel: null,
    ));
    try {
      final queryParameter = {
        'userId': userId,
      };
      final res = await _repo.fetchProfile(queryParameter: queryParameter);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            UserProfileModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(userProfileModel: parsed);
        _logEvent('fetchOtherProfile');
        return true;
      } else {
        log.d(res.message ?? 'Other User Profile fetch failed');
        return false;
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchOtherProfile',
        errorCode: 'Fetch Other Profile Error',
      );
      return false;
    } finally {
      _setLoaders(state.copyWith(isFetchingOtherProfile: false));
    }
  }

  Future<void> patchProfile(
    BuildContext context, {
    required bool toGoBack,
    required Map<String, dynamic> body,
  }) async {
    _setLoaders(state.copyWith(isPatchingProfile: true));
    try {
      final res = await _repo.patchProfile(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _logEvent('patchProfile');
        if (context.mounted) {
          showNewCustomDialog(
              context, res.message ?? 'Profile updated successfully');
        }
        if (toGoBack == true) goBack();
        fetchProfile();
      } else {
        log.d(res.message ?? 'Patch profile failed');
        showMessageDialog(res.message ?? 'Unable to patch profile');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'patchProfile',
        errorCode: 'Patch Profile Error',
      );
    } finally {
      _setLoaders(state.copyWith(isPatchingProfile: false));
    }
  }

  Future<void> changePassword(
    BuildContext context, {
    required String oldPassword,
    required String newPassword,
  }) async {
    _setLoaders(state.copyWith(isChangingPasswordSetting: true));
    try {
      final body = {
        "userId": HiveStorage.userId,
        "oldPassword": oldPassword,
        "newPassword": newPassword,
      };
      final res = await _repo.changePassword(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _logEvent('changePassword');
        if (context.mounted) {
          showNewCustomDialog(
              context, res.message ?? 'Password changed successfully');
        }
      } else {
        log.d(res.message ?? 'Change password failed');
        showMessageDialog(res.message ?? 'Unable to change password');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'changePassword',
        errorCode: 'Change Password Error',
      );
    } finally {
      _setLoaders(state.copyWith(isChangingPasswordSetting: false));
    }
  }

  Future<void> deleteAccount(
    BuildContext context, {
    required String reason,
  }) async {
    _setLoaders(state.copyWith(isDeletingAccount: true));
    try {
      final body = {
        "userId": HiveStorage.userId,
        "email": HiveStorage.userEmail,
        "reason": reason,
      };
      final res = await _repo.deleteAccount(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(responseModel: parsed);
        _logEvent('deleteAccount');
        if (context.mounted) {
          showNewCustomDialog(
            context,
            res.message ?? 'User Account deleted successfully',
          );
          ref.read(phoneVerificationProvider.notifier).logout();
        }
      } else {
        log.d(res.message ?? 'Failed to delete account');
        showMessageDialog(res.message ?? 'Unable to delete account');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'deleteAccount',
        errorCode: 'Delete Account Error',
      );
    } finally {
      _setLoaders(state.copyWith(isDeletingAccount: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  PREFERENCES
  /// ----------------------------------------------------------------------------

  Future<void> fetchPreferences() async {
    _setLoaders(state.copyWith(isFetchingPreferences: true));
    try {
      final queryParameter = {
        'userId': HiveStorage.userId,
      };
      final res = await _repo.fetchPreferences(queryParameter: queryParameter);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            PreferenceModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(preferenceModel: parsed);
        _logEvent('fetchPreferences');
      } else {
        log.d(res.message ?? 'Fetch preferences failed');
        showMessageDialog(res.message ?? 'Unable to fetch preferences');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchPreferences',
        errorCode: 'Fetch Preferences Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingPreferences: false));
    }
  }

  Future<void> patchPreferences({
    required UserPreferenceRequestModel userPreferenceRequestModel,
  }) async {
    _setLoaders(state.copyWith(isPatchingPreferences: true));
    log.d('Preference Body: ${userPreferenceRequestModel.toJson()}');

    try {
      final res = await _repo.patchPreferences(
        body: userPreferenceRequestModel.toJson(),
      );

      if (res.isSuccessful && res.data != null) {
        final parsed = ResponseModel.fromJson(
          Map<String, dynamic>.from(res.data),
        );
        state = state.copyWith(responseModel: parsed);
        _logEvent('patchPreferences');
        goBack();
        fetchPreferences();
      } else {
        log.d(res.message ?? 'Patch preferences failed');
        showMessageDialog(res.message ?? 'Unable to update preferences');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'patchPreferences',
        errorCode: 'Patch Preferences Error',
      );
    } finally {
      _setLoaders(state.copyWith(isPatchingPreferences: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  NOTIFICATIONSS
  /// ----------------------------------------------------------------------------

  Future<void> fetchNotifications() async {
    _setLoaders(state.copyWith(isFetchingNotfications: true));
    try {
      final queryParameter = {
        'userId': HiveStorage.userId,
      };
      final res =
          await _repo.fetchNotifications(queryParameter: queryParameter);
      if (res.isSuccessful && res.data != null) {
        final parsed = NotificationSettingsModel.fromJson(
            Map<String, dynamic>.from(res.data));
        state = state.copyWith(notificationSettingsModel: parsed);
        _logEvent('fetchNotifications');
      } else {
        log.d(res.message ?? 'Fetch notification failed');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchNotifications',
        errorCode: 'Fetch Notification Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingNotfications: false));
    }
  }

  Future<void> patchNotification({
    required NotificationInfo notificationInfo,
    PatchScope scope = PatchScope.fullInfo,
  }) async {
    _setLoaders(state.copyWith(isPatchingNotifications: true));

    final platform = Platform.isIOS
        ? DevicePlatform.iOS
        : Platform.isAndroid
            ? DevicePlatform.android
            : DevicePlatform.unknown;

    final uid = HiveStorage.userId.toString();
    final fcm = HiveStorage.fcmToken;
    final did = HiveStorage.deviceId;
    final dname = HiveStorage.deviceName;
    final ver = HiveStorage.appVersion;

    if (fcm.isEmpty || did.isEmpty || dname.isEmpty) {
      log.d('Missing token: $fcm  deviceId: $did  or deviceName: $dname');
      _setLoaders(state.copyWith(isPatchingNotifications: false));
      return;
    }

    final req = NotificationPatchRequest.fromInfo(
      userId: uid,
      token: fcm,
      platform: platform,
      deviceId: did,
      deviceName: dname,
      appVersion: ver,
      info: notificationInfo,
    );

    final body = req.toJson();
    switch (scope) {
      case PatchScope.userIdOnly:
        body
          ..removeWhere((k, _) => k != 'userId')
          ..update('userId', (v) => v, ifAbsent: () => uid);
        break;

      case PatchScope.fcmTokenOnly:
        body
          ..clear()
          ..addAll({
            'userId': uid,
            'token': fcm,
            'platform': platformToString(platform),
            'deviceId': did,
            'deviceName': dname,
            'appVersion': ver,
          });
        break;

      case PatchScope.fullInfo:
        break;
    }

    log.d('Notification Body: $body');

    try {
      final res = await _repo.patchNotification(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed = ResponseModel.fromJson(
          Map<String, dynamic>.from(res.data),
        );
        state = state.copyWith(responseModel: parsed);
        _logEvent('patchNotification');
      } else {
        log.d(res.message ?? 'Update notification failed');
        // showMessageDialog(res.message ?? 'Unable to update notification');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'patchNotification',
        errorCode: 'Patch Notification Error',
      );
    } finally {
      _setLoaders(state.copyWith(isPatchingNotifications: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  AUDIOS
  /// ----------------------------------------------------------------------------

  Future<void> fetchAudios() async {
    _setLoaders(state.copyWith(isFetchingAudios: true));
    try {
      final queryParameter = {
        'userId': HiveStorage.userId,
      };

      final res = await _repo.fetchAudios(queryParameter: queryParameter);
      if (res.isSuccessful && res.data != null) {
        final parsed = AudioModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(audioModel: parsed);

        _logEvent('fetchAudios');
        log.i('Audios fetched successfully');
      } else {
        log.d(res.message ?? 'Fetch audios failed');
        showMessageDialog(res.message ?? 'Unable to fetch audios');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchAudios',
        errorCode: 'Fetch Audios Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingAudios: false));
    }
  }

  Future<void> createAudio({
    required String fileId,
    required String promptQuestion,
  }) async {
    _setLoaders(state.copyWith(isCreatingAudio: true));
    try {
      final body = {
        "userId": HiveStorage.userId,
        "fileId": fileId,
        "promptQuestion": promptQuestion,
      };
      final res = await _repo.createAudio(body: body);
      if (res.isSuccessful && res.data != null) {
        _logEvent('createAudio');
        log.i('Audio created successfully');

        fetchAudios();
      } else {
        log.d(res.message ?? 'Create audio failed');
        showMessageDialog(res.message ?? 'Unable to create audio');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'createAudio',
        errorCode: 'Create Audio Error',
      );
    } finally {
      _setLoaders(state.copyWith(isCreatingAudio: false));
    }
  }

  Future<void> updateAudio({
    required String fileId,
    required String docId,
    required String promptQuestion,
  }) async {
    final body = {
      "userId": HiveStorage.userId,
      "docId": docId,
      "fileId": fileId,
      "promptQuestion": promptQuestion,
    };
    _setLoaders(state.copyWith(isUpdatingAudio: true));
    try {
      final res = await _repo.updateAudio(body: body);
      if (res.isSuccessful && res.data != null) {
        _logEvent('updateAudio');
        log.i('Audio updated successfully');
        fetchAudios();
      } else {
        log.d(res.message ?? 'Update audio failed');
        showMessageDialog(res.message ?? 'Unable to update audio');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'updateAudio',
        errorCode: 'Update Audio Error',
      );
    } finally {
      _setLoaders(state.copyWith(isUpdatingAudio: false));
    }
  }

  Future<void> deleteAudio({
    required String docId,
    required String fileId,
    required String promptQuestion,
  }) async {
    final body = {
      "userId": HiveStorage.userId,
      "docId": docId,
      "fileId": fileId,
      "promptQuestion": promptQuestion,
    };
    _setLoaders(state.copyWith(isDeletingAudio: true));
    try {
      final res = await _repo.deleteAudio(body: body);
      if (res.isSuccessful && res.data != null) {
        _logEvent('deleteAudio');
        log.i('Audio deleted successfully');
        fetchAudios();
      } else {
        log.d(res.message ?? 'Delete audio failed');
        showMessageDialog(res.message ?? 'Unable to delete audio');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'deleteAudio',
        errorCode: 'Delete Audio Error',
      );
    } finally {
      _setLoaders(state.copyWith(isDeletingAudio: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  PLANS
  /// ----------------------------------------------------------------------------

  Future<void> fetchPlans() async {
    _setLoaders(state.copyWith(isFetchingPlans: true));
    try {
      final res = await _repo.fetchPlans();
      if (res.isSuccessful && res.data != null) {
        final parsed =
            PlansModelRes.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(plansModelRes: parsed);
        _logEvent('fetchPlans');
      } else {
        log.d(res.message ?? 'Fetch Plans failed');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchPlans',
        errorCode: 'Fetch Plans Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingPlans: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  UPLOAD VERIFICATION
  /// ----------------------------------------------------------------------------

  Future<void> uploadVerification({
    required List<String> photoIds,
    required List<String> videoIds,
  }) async {
    final body = {
      "userId": HiveStorage.userId,
      "photoIds": photoIds, // ✅ Use the actual photoIds parameter
      "videoIds": videoIds, // ✅ Use the actual videoIds parameter
    };
    _setLoaders(state.copyWith(isUploadingVerification: true));
    try {
      final res = await _repo.uploadVerification(body: body);
      if (res.isSuccessful && res.data != null) {
        _logEvent('uploadVerification');
        log.i('Verification uploaded successfully');
        // ✅ Show success message
        showMessageDialog(res.message ?? 'Verification submitted successfully');
        // ✅ Refresh profile to show verification status
        fetchProfile();
        // ✅ Navigate back
        goBack();
      } else {
        log.d(res.message ?? 'Verification upload failed');
        showMessageDialog(res.message ?? 'Unable to upload verification');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'uploadVerification',
        errorCode: 'Verification Upload Error',
      );
    } finally {
      _setLoaders(state.copyWith(isUploadingVerification: false));
    }
  }

  List<Collections> getPrompts(ProfileDetailsInfo profileDetailsInfo) {
    List<Collections> prompts = [];
    for (Collections collection in profileDetailsInfo.collections ?? []) {
      if (collection.type?.toLowerCase() == "prompt") {
        prompts.add(collection);
      }
    }
    return prompts;
  }

  void updateState(
    BuildContext context, {
    Map<String, dynamic>? data,
  }) {
    if (context.mounted) {
      state = state.copyWith(
        profileDetails: data?["profileDetails"],
        otherProfileDetails: data?["otherProfileDetails"],
        customProfileDetails: data?["customProfileDetails"],
        isFetchingProfile: data?["isFetchingProfile"],
        hideCompletionState: data?["hideCompletionBox"],
        isFetchingOtherProfile: data?["isFetchingOtherProfile"],
      );
    }
  }

  void openPromptCommentDialog(
    BuildContext context, {
    required String type,
    String? imageUrl,
    Collections? promptInfo,
    int? index,
  }) {
    showCustomDialog(
      context,
      allowDismissal: false,
      child: type == "image"
          ? ImageDialogBox(imageUrl: imageUrl!)
          : PromptDialogBox(promptInfo: promptInfo!),
    );
  }
}
