import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/model/onboarding/prompt_model_response.dart';
import 'package:swipe/model/profile/preference_model_res.dart';
import 'package:swipe/model/profile/settings_model_res.dart';
import 'package:swipe/model/profile/user_profile_res.dart';
import 'package:swipe/modules/authentication/data/state/ui_handler_state.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/profile/data/state/auth_info.dart';
import 'package:swipe/modules/profile/model/audio_model.dart';
import 'package:swipe/modules/profile/model/notification_settings_model.dart';
import 'package:swipe/modules/profile/model/plans_model_res.dart';

class ProfileViewState {
  final bool isFetchingSettings;
  final bool isUpdatingSettings;
  final bool isFetchingProfile;
  final bool isFetchingOtherProfile;
  final bool isPatchingProfile;
  final bool isDeletingAccount;
  final bool isFetchingPreferences;
  final bool isPatchingPreferences;
  final bool isFetchingNotfications;
  final bool isPatchingNotifications;
  final bool isChangingPasswordSetting;
  final bool isUploadingVerification;

  final bool isFetchingAudios;
  final bool isCreatingAudio;
  final bool isUpdatingAudio;
  final bool isDeletingAudio;
  final bool isFetchingPlans;

  final String? errorMessage;

  final UIHandlerState? uiHandler;
  final AuthInfo? authInfo;
  final ResponseModel? responseModel;

  final UserProfileModel? userProfileModel;
  final ProfileDetailsInfo? profileDetails;
  final ProfileDetailsInfo? otherProfileDetails;
  final ProfileDetailsInfo? customProfileDetails;
  final bool isMe;
  final bool hideCompletionState;

  final PreferenceModel? preferenceModel;
  final SettingsModel? settingsModel;
  final PromptModelResponse? promptModelResponse;
  final AudioModel? audioModel;
  final PlansModelRes? plansModelRes;
  final NotificationSettingsModel? notificationSettingsModel;

  const ProfileViewState({
    this.isFetchingSettings = false,
    this.isUpdatingSettings = false,
    this.isFetchingProfile = false,
    this.isFetchingOtherProfile = false,
    this.isPatchingProfile = false,
    this.isDeletingAccount = false,
    this.isFetchingPreferences = false,
    this.isPatchingPreferences = false,
    this.isFetchingNotfications = false,
    this.isPatchingNotifications = false,
    this.isChangingPasswordSetting = false,
    this.isUploadingVerification = false,
    this.isFetchingAudios = false,
    this.isCreatingAudio = false,
    this.isUpdatingAudio = false,
    this.isDeletingAudio = false,
    this.isFetchingPlans = false,
    this.errorMessage,
    this.authInfo,
    this.uiHandler,
    this.responseModel,
    this.userProfileModel,
    this.profileDetails,
    this.otherProfileDetails,
    this.customProfileDetails,
    this.isMe = false,
    this.hideCompletionState = false,
    this.preferenceModel,
    this.settingsModel,
    this.promptModelResponse,
    this.audioModel,
    this.plansModelRes,
    this.notificationSettingsModel,
  });

  ProfileViewState copyWith({
    bool? isFetchingSettings,
    bool? isUpdatingSettings,
    bool? isFetchingProfile,
    bool? isFetchingOtherProfile,
    bool? isPatchingProfile,
    bool? isDeletingAccount,
    bool? isFetchingPreferences,
    bool? isPatchingPreferences,
    bool? isFetchingNotfications,
    bool? isPatchingNotifications,
    bool? isChangingPasswordSetting,
    bool? isUploadingVerification,
    bool? isFetchingAudios,
    bool? isCreatingAudio,
    bool? isUpdatingAudio,
    bool? isDeletingAudio,
    bool? isFetchingPlans,
    String? errorMessage,
    AuthInfo? authInfo,
    UIHandlerState? uiHandler,
    ResponseModel? responseModel,
    UserProfileModel? userProfileModel,
    ProfileDetailsInfo? profileDetails,
    ProfileDetailsInfo? otherProfileDetails,
    ProfileDetailsInfo? customProfileDetails,
    bool? isMe,
    bool? hideCompletionState,
    PreferenceModel? preferenceModel,
    SettingsModel? settingsModel,
    PromptModelResponse? promptModelResponse,
    AudioModel? audioModel,
    PlansModelRes? plansModelRes,
    NotificationSettingsModel? notificationSettingsModel,
  }) {
    return ProfileViewState(
      isFetchingSettings: isFetchingSettings ?? this.isFetchingSettings,
      isUpdatingSettings: isUpdatingSettings ?? this.isUpdatingSettings,
      isFetchingProfile: isFetchingProfile ?? this.isFetchingProfile,
      isFetchingOtherProfile:
          isFetchingOtherProfile ?? this.isFetchingOtherProfile,
      isPatchingProfile: isPatchingProfile ?? this.isPatchingProfile,
      isDeletingAccount: isDeletingAccount ?? this.isDeletingAccount,
      isFetchingPreferences:
          isFetchingPreferences ?? this.isFetchingPreferences,
      isPatchingPreferences:
          isPatchingPreferences ?? this.isPatchingPreferences,
      isFetchingNotfications:
          isFetchingNotfications ?? this.isFetchingNotfications,
      isPatchingNotifications:
          isPatchingNotifications ?? this.isPatchingNotifications,
      isChangingPasswordSetting:
          isChangingPasswordSetting ?? this.isChangingPasswordSetting,
      isUploadingVerification:
          isUploadingVerification ?? this.isUploadingVerification,
      isFetchingAudios: isFetchingAudios ?? this.isFetchingAudios,
      isCreatingAudio: isCreatingAudio ?? this.isCreatingAudio,
      isUpdatingAudio: isUpdatingAudio ?? this.isUpdatingAudio,
      isDeletingAudio: isDeletingAudio ?? this.isDeletingAudio,
      isFetchingPlans: isFetchingPlans ?? this.isFetchingPlans,
      errorMessage: errorMessage ?? this.errorMessage,
      authInfo: authInfo ?? this.authInfo,
      uiHandler: uiHandler ?? this.uiHandler,
      responseModel: responseModel ?? this.responseModel,
      userProfileModel: userProfileModel ?? this.userProfileModel,
      profileDetails: profileDetails ?? this.profileDetails,
      otherProfileDetails: otherProfileDetails ?? this.otherProfileDetails,
      customProfileDetails: customProfileDetails ?? this.customProfileDetails,
      isMe: isMe ?? this.isMe,
      hideCompletionState: hideCompletionState ?? this.hideCompletionState,
      preferenceModel: preferenceModel ?? this.preferenceModel,
      settingsModel: settingsModel ?? this.settingsModel,
      promptModelResponse: promptModelResponse ?? this.promptModelResponse,
      audioModel: audioModel ?? this.audioModel,
      plansModelRes: plansModelRes ?? this.plansModelRes,
      notificationSettingsModel:
          notificationSettingsModel ?? this.notificationSettingsModel,
    );
  }
}
