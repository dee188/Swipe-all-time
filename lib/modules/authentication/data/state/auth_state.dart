import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/model/onboarding/create_account_response.dart';
import 'package:swipe/model/onboarding/image_model_res.dart';
import 'package:swipe/model/onboarding/login_response.dart';
import 'package:swipe/model/onboarding/prompt_model_response.dart';
import 'package:swipe/model/onboarding/sys_response.dart';
import 'package:swipe/modules/authentication/data/state/ui_handler_state.dart';
import 'package:swipe/modules/profile/data/state/auth_info.dart';

class AuthViewState {
  // ─── Loaders ────────────────────────────────────────────────────────────────
  final bool isSysAuthLoading;
  final bool isLoggingIn;
  final bool isCreatingAccount;
  final bool isUpdatingEmail;
  final bool isResettingPassword;
  final bool isForgotPassLoading;
  final bool isChangingPassword;
  final bool isSendingOtp;
  final bool isLoadingNearByStores;
  final bool isLoadingCategories;
  final bool isVerfiyingOtp;
  final bool isGettingOtp;
  final bool isVerifyingUser;
  final bool isLoadingSocialAuth;
  final bool isFetchingPrompts;
  final bool isCreatingPrompt;
  final bool isUpdatingPrompt;
  final bool isDeletingPrompt;

  final bool isUpdatingName;
  final bool isUpdatingDOB;
  final bool isUpdatingHOE;
  final bool isUpdatingGender;
  final bool isUploadingImage;
  final bool isUpdatingGenderPreference;
  final bool isUpdatingReligion;
  final bool isUpdatingEthnicity;
  final bool isUpdatingDrinkingSmoking;
  final bool isUpdatingRelationshipIntention;
  final bool isUpdatingInterest;
  final bool isUpdatingAgeRangeDistance;
  final bool isUpdatingBio;
  final bool isUpdatingLocation;

  // 🔄 NEW: Image states from screenshot
  final bool isFetchingImage;
  final bool isCreatingImage;
  final bool isUpdatingImage;
  final bool isDeletingImage;

  // ─── Strings ─────────────────────────────────────────────────────────────
  final String? successMessage;
  final String? errorMessage;

  // ─── Data ───────────────────────────────────────────────────────────────────
  final UIHandlerState? uiHandler;
  final AuthResponse? authInfo;
  final ResponseModel? responseModel;
  final LoginResponse? loginResponse;
  final SysResponse? sysResponse;
  final CreateAccountResponse? createAccountResponse;
  final PromptModelResponse? promptModelResponse;
  final ImageModelResponse? imageModelResponse;

  AuthViewState({
    this.isSysAuthLoading = false,
    this.isLoggingIn = false,
    this.isCreatingAccount = false,
    this.isUpdatingEmail = false,
    this.isResettingPassword = false,
    this.isForgotPassLoading = false,
    this.isChangingPassword = false,
    this.isSendingOtp = false,
    this.isLoadingNearByStores = false,
    this.isLoadingCategories = false,
    this.isVerfiyingOtp = false,
    this.isGettingOtp = false,
    this.isVerifyingUser = false,
    this.isLoadingSocialAuth = false,
    this.isFetchingPrompts = false,
    this.isCreatingPrompt = false,
    this.isUpdatingPrompt = false,
    this.isDeletingPrompt = false,
    this.isUpdatingName = false,
    this.isUpdatingDOB = false,
    this.isUpdatingHOE = false,
    this.isUpdatingGender = false,
    this.isUploadingImage = false,
    this.isUpdatingGenderPreference = false,
    this.isUpdatingReligion = false,
    this.isUpdatingEthnicity = false,
    this.isUpdatingDrinkingSmoking = false,
    this.isUpdatingRelationshipIntention = false,
    this.isUpdatingInterest = false,
    this.isUpdatingAgeRangeDistance = false,
    this.isUpdatingBio = false,
    this.isUpdatingLocation = false,
    this.isFetchingImage = false,
    this.isCreatingImage = false,
    this.isUpdatingImage = false,
    this.isDeletingImage = false,
    this.successMessage,
    this.errorMessage,
    this.authInfo,
    this.uiHandler,
    this.responseModel,
    this.loginResponse,
    this.sysResponse,
    this.createAccountResponse,
    this.promptModelResponse,
    this.imageModelResponse,
  });

  AuthViewState copyWith({
    bool? isSysAuthLoading,
    bool? isLoggingIn,
    bool? isCreatingAccount,
    bool? isUpdatingEmail,
    bool? isResettingPassword,
    bool? isForgotPassLoading,
    bool? isChangingPassword,
    bool? isLoadingNearByStores,
    bool? isLoadingCategories,
    bool? isSendingOtp,
    bool? isVerfiyingOtp,
    bool? isGettingOtp,
    bool? isVerifyingUser,
    bool? isLoadingSocialAuth,
    bool? isFetchingPrompts,
    bool? isCreatingPrompt,
    bool? isUpdatingPrompt,
    bool? isDeletingPrompt,
    bool? isUpdatingName,
    bool? isUpdatingDOB,
    bool? isUpdatingHOE,
    bool? isUpdatingGender,
    bool? isUploadingImage,
    bool? isUpdatingGenderPreference,
    bool? isUpdatingReligion,
    bool? isUpdatingEthnicity,
    bool? isUpdatingDrinkingSmoking,
    bool? isUpdatingRelationshipIntention,
    bool? isUpdatingInterest,
    bool? isUpdatingAgeRangeDistance,
    bool? isUpdatingBio,
    bool? isUpdatingLocation,
    bool? isFetchingImage,
    bool? isCreatingImage,
    bool? isUpdatingImage,
    bool? isDeletingImage,
    String? successMessage,
    String? errorMessage,
    AuthResponse? authInfo,
    UIHandlerState? uiHandler,
    ResponseModel? responseModel,
    LoginResponse? loginResponse,
    SysResponse? sysResponse,
    CreateAccountResponse? createAccountResponse,
    PromptModelResponse? promptModelResponse,
    ImageModelResponse? imageModelResponse,
  }) {
    return AuthViewState(
      isSysAuthLoading: isSysAuthLoading ?? this.isSysAuthLoading,
      isLoggingIn: isLoggingIn ?? this.isLoggingIn,
      isCreatingAccount: isCreatingAccount ?? this.isCreatingAccount,
      isUpdatingEmail: isUpdatingEmail ?? this.isUpdatingEmail,
      isResettingPassword: isResettingPassword ?? this.isResettingPassword,
      isForgotPassLoading: isForgotPassLoading ?? this.isForgotPassLoading,
      isChangingPassword: isChangingPassword ?? this.isChangingPassword,
      isLoadingNearByStores:
          isLoadingNearByStores ?? this.isLoadingNearByStores,
      isLoadingCategories: isLoadingCategories ?? this.isLoadingCategories,
      isSendingOtp: isSendingOtp ?? this.isSendingOtp,
      isVerfiyingOtp: isVerfiyingOtp ?? this.isVerfiyingOtp,
      isGettingOtp: isGettingOtp ?? this.isGettingOtp,
      isVerifyingUser: isVerifyingUser ?? this.isVerifyingUser,
      isLoadingSocialAuth: isLoadingSocialAuth ?? this.isLoadingSocialAuth,
      isFetchingPrompts: isFetchingPrompts ?? this.isFetchingPrompts,
      isCreatingPrompt: isCreatingPrompt ?? this.isCreatingPrompt,
      isUpdatingPrompt: isUpdatingPrompt ?? this.isUpdatingPrompt,
      isDeletingPrompt: isDeletingPrompt ?? this.isDeletingPrompt,
      isUpdatingName: isUpdatingName ?? this.isUpdatingName,
      isUpdatingDOB: isUpdatingDOB ?? this.isUpdatingDOB,
      isUpdatingHOE: isUpdatingHOE ?? this.isUpdatingHOE,
      isUpdatingGender: isUpdatingGender ?? this.isUpdatingGender,
      isUploadingImage: isUploadingImage ?? this.isUploadingImage,
      isUpdatingGenderPreference:
          isUpdatingGenderPreference ?? this.isUpdatingGenderPreference,
      isUpdatingReligion: isUpdatingReligion ?? this.isUpdatingReligion,
      isUpdatingEthnicity: isUpdatingEthnicity ?? this.isUpdatingEthnicity,
      isUpdatingDrinkingSmoking:
          isUpdatingDrinkingSmoking ?? this.isUpdatingDrinkingSmoking,
      isUpdatingRelationshipIntention: isUpdatingRelationshipIntention ??
          this.isUpdatingRelationshipIntention,
      isUpdatingInterest: isUpdatingInterest ?? this.isUpdatingInterest,
      isUpdatingAgeRangeDistance:
          isUpdatingAgeRangeDistance ?? this.isUpdatingAgeRangeDistance,
      isUpdatingBio: isUpdatingBio ?? this.isUpdatingBio,
      isUpdatingLocation: isUpdatingLocation ?? this.isUpdatingLocation,
      isFetchingImage: isFetchingImage ?? this.isFetchingImage,
      isCreatingImage: isCreatingImage ?? this.isCreatingImage,
      isUpdatingImage: isUpdatingImage ?? this.isUpdatingImage,
      isDeletingImage: isDeletingImage ?? this.isDeletingImage,
      successMessage: successMessage ?? this.successMessage,
      errorMessage: errorMessage ?? this.errorMessage,
      authInfo: authInfo ?? this.authInfo,
      uiHandler: uiHandler ?? this.uiHandler,
      responseModel: responseModel ?? this.responseModel,
      loginResponse: loginResponse ?? this.loginResponse,
      sysResponse: sysResponse ?? this.sysResponse,
      createAccountResponse:
          createAccountResponse ?? this.createAccountResponse,
      promptModelResponse: promptModelResponse ?? this.promptModelResponse,
      imageModelResponse: imageModelResponse ?? this.imageModelResponse,
    );
  }
}
