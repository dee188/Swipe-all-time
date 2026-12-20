import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' as getx;
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/local_data/local_data.dart';
import 'package:swipe/core/local_data/local_data_handler.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/app_analytics.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/model/onboarding/create_account_response.dart';
import 'package:swipe/model/onboarding/image_model_res.dart';
import 'package:swipe/model/onboarding/login_response.dart';
import 'package:swipe/model/onboarding/prompt_model_response.dart';
import 'package:swipe/model/onboarding/sys_response.dart';
import 'package:swipe/model/profile/user_image_req.dart';
import 'package:swipe/modules/authentication/data/impl/auth_repo_impl.dart';
import 'package:swipe/modules/authentication/data/state/auth_state.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/profile/data/state/auth_info.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

/// Provider
final authViewModelProvider =
    NotifierProvider<AuthViewModel, AuthViewState>(AuthViewModel.new);

/// View-model
class AuthViewModel extends Notifier<AuthViewState> {
  late final UIHandler uiHandler;

  @override
  AuthViewState build() {
    uiHandler = ref.read(authenticationUIHandlerProvider);
    return AuthViewState();
  }

  AuthRepositoryImpl get _repo => ref.read(authRepoProvider);

  /// ----------------------------------------------------------------------------
  /// UI Helpers
  /// ----------------------------------------------------------------------------

  void clearErrorMessage() {
    state = state.copyWith(
      errorMessage: null,
      successMessage: null,
    );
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

  void showNewCustomDialog(String? message) {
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

  void _setLoaders(AuthViewState newState) => state = newState;

  void setSocialAuthLoading(bool value) {
    state = state.copyWith(isLoadingSocialAuth: value);
  }

  void _logEvent(String name) {
    AppAnalytics.logEvent(
      name: name,
      parameters: {'status': 'success'},
    );
  }

  void loadingBottomSHeet(
    AuthViewState newState,
    String title,
    String subtitle,
  ) {
    HelperFunctions.openBottomSheetLoader(
      title,
      subtitle,
    );
  }

  /// ----------------------------------------------------------------------------
  /// Navigation
  /// ----------------------------------------------------------------------------

  void goBack() => getx.Get.back();

  void closeModal(int numberOfScreens) => getx.Get.close(numberOfScreens);

  Future<void> _navigateAfterOnboarding() async {
    try {
      // ✅ Safely read the stored last onboarding path
      final String? lastOnboardingPath = LocalDataHandler.fetchData(
        itemKey: LocalDataString.lastOnboardingPath,
      );

      // ✅ Determine destination
      final String targetRoute = (lastOnboardingPath?.isNotEmpty == true)
          ? lastOnboardingPath!
          : Routes.dashboardScreen;

      // ✅ Prevent navigation loop if already on the target route
      if (getx.Get.currentRoute != targetRoute) {
        await getx.Get.offAllNamed(targetRoute);
      }

      // ✅ Mark onboarding as complete (after successful navigation)
      await LocalDataHandler.storeData(
        itemKey: LocalDataString.stillOnboarding,
        data: false,
      );

      LoggerService.logInfo('Navigated to: $targetRoute');
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'Failed to navigate after onboarding',
      );
    }
  }

  void _navigateToNamedPage(String page) {
    if (getx.Get.currentRoute != page) {
      getx.Get.toNamed(page);
    }
  }

  void _navigateOffNamedPage(String page, {Object? arguments}) {
    if (getx.Get.currentRoute != page) {
      getx.Get.offNamed(page, arguments: arguments);
    }
  }

  /// ----------------------------------------------------------------------------
  /// System Auth
  /// ----------------------------------------------------------------------------

  Future<void> sysAuth() async {
    _setLoaders(state.copyWith(isSysAuthLoading: true));

    try {
      final body = {
        "phone": "+440385008432",
        "password": "password123?@",
      };
      final res = await _repo.sysAuth(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            SysResponse.fromJson(Map<String, dynamic>.from(res.data));
        HiveStorage.sysAuthToken = parsed.data?.token ?? '';
        state = state.copyWith(
          sysResponse: parsed,
          successMessage: res.message,
        );
        _logEvent('sysAuth');
      } else {
        log.d(res.message ?? 'SysAuth failed');
        // showMessageDialog(res.message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'sysAuth',
        errorCode: 'SysAuth Error',
      );
    } finally {
      _setLoaders(state.copyWith(isSysAuthLoading: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  LOGIN
  /// ----------------------------------------------------------------------------
  Future<void> login(
    BuildContext context, {
    required String phone,
    required String password,
  }) async {
    _setLoaders(state.copyWith(isLoggingIn: true));
    try {
      final notifier = ref.read(profileViewModelProvider.notifier);
      final body = {
        "phone": phone,
        "password": password,
      };

      log.d('Attempting to login with body: $body');
      final res = await _repo.login(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            LoginResponse.fromJson(Map<String, dynamic>.from(res.data));
        HiveStorage.accessToken = parsed.data?.token ?? '';
        HiveStorage.userId = parsed.data?.userId ?? '';

        state = state.copyWith(
          loginResponse: parsed,
          successMessage: res.message,
        );

        AppWriteServices.createPushTarget(
          userId: HiveStorage.userId.toString(),
        );

        if (parsed.data?.userId != null) {
          notifier.fetchProfile();
        }

        _logEvent('login');
      } else {
        log.d(res.message ?? 'Login failed');

        final message = (res.message ?? res.data['error']);
        state = state.copyWith(errorMessage: message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'login',
        errorCode: 'Login Error',
      );
    } finally {
      _setLoaders(state.copyWith(isLoggingIn: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  CREATE ACCOUNT
  /// ----------------------------------------------------------------------------
  Future<void> createAccount(
    BuildContext context, {
    required String phone,
    required String password,
    required String confirmPassword,
  }) async {
    _setLoaders(state.copyWith(isCreatingAccount: true));

    try {
      loadingBottomSHeet(
        state.copyWith(isCreatingAccount: true),
        "Creating Password",
        "Please hold while we create your password",
      );

      final body = {
        "phone": phone,
        "password": password,
        "confirmPassword": confirmPassword,
      };

      final res = await _repo.createAccount(body: body);

      if (res.isSuccessful &&
          res.data != null &&
          res.data is Map<String, dynamic>) {
        final parsed = CreateAccountResponse.fromJson(
          Map<String, dynamic>.from(res.data!),
        );
        state = state.copyWith(
          createAccountResponse: parsed,
          successMessage: res.message,
        );

        HiveStorage.accessToken = parsed.data?.token ?? '';
        HiveStorage.userId = parsed.data?.userId ?? '';

        _logEvent('createAccount');
        AppWriteServices.createPushTarget(
          userId: HiveStorage.userId.toString(),
        );
        closeModal(1);

        showActionDialog(
          title: "Password Successfully created",
          message:
              "You have successfully created a secured password for your account.",
          buttonText: "Continue",
          onActionPressed: () async {
            getx.Get.offNamedUntil(
              Routes.createEmailScreen,
              ModalRoute.withName(Routes.onboardingMain),
            );
          },
        );
      } else {
        log.d('Pass Details: ${res.message ?? 'Create account failed'}');
        goBack();

        // Delay toast to ensure widget tree stabilizes
        await Future.delayed(Duration(milliseconds: 300));

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Error creating password',
          );
        }
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'createAccount',
        errorCode: 'Create Account Error',
      );
    } finally {
      _setLoaders(state.copyWith(isCreatingAccount: false));
    }
  }

  Future<void> updateEmail(
    BuildContext context, {
    required String email,
  }) async {
    _setLoaders(state.copyWith(isUpdatingEmail: true));

    try {
      loadingBottomSHeet(
        state.copyWith(isVerfiyingOtp: true),
        "Registering Email",
        "Please hold while we register your email",
      );
      final body = {
        "userId": HiveStorage.userId,
        "email": email,
      };
      final res = await _repo.updateEmail(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateEmail');
        _navigateOffNamedPage(
          Routes.notificationPermissionScreen,
          arguments: false,
        );
        log.d(res.message ?? 'Email updated successfully');
      } else {
        log.d(res.message ?? 'Update email failed');
        goBack();
        // Delay toast to ensure widget tree stabilizes
        await Future.delayed(Duration(milliseconds: 300));

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Error creating password',
          );
        }
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'updateEmail',
        errorCode: 'Update Email Error',
      );
    } finally {
      _setLoaders(state.copyWith(isUpdatingEmail: false));
    }
  }

  Future<void> sendOtp({
    required String phone,
  }) async {
    _setLoaders(state.copyWith(isSendingOtp: true));

    try {
      final body = {
        'phone': phone,
      };
      final res = await _repo.sendOtp(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('sendOtp');
        showMessageDialog("OTP sent successfully.");
        _navigateToNamedPage(Routes.onboardingOTPScreen);
      } else {
        log.d(res.message ?? 'Send OTP failed');
        final message = (res.message ?? res.data['error']);
        state = state.copyWith(
          errorMessage: res.message,
        );
        showMessageDialog(message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'sendOtp',
        errorCode: 'Send OTP Error',
      );
    } finally {
      _setLoaders(state.copyWith(isSendingOtp: false));
    }
  }

  Future<void> verifyOtp(
    BuildContext context, {
    required String phone,
    required String otpCode,
  }) async {
    loadingBottomSHeet(
      state.copyWith(isVerfiyingOtp: true),
      "Verifying Number",
      "Please hold on while we send you an OTP",
    );

    try {
      final body = {
        "phone": phone,
        "code": otpCode,
      };
      final res = await _repo.verifyOtp(body: body);
      if (res.isSuccessful && res.data != null) {
        _logEvent('verifyOtp');
        goBack();
        showActionDialog(
          title: "Your code is correct!",
          message:
              "Your phone number has been verified, you can now proceed to set up your password",
          buttonText: "Set Password",
          onActionPressed: () async {
            getx.Get.offNamedUntil(
              Routes.createPasswordScreen,
              ModalRoute.withName(
                Routes.onboardingMain,
              ),
            );
          },
        );
      } else {
        log.d(res.message ?? 'Verify OTP failed');
        goBack();
        // Delay toast to ensure widget tree stabilizes
        await Future.delayed(Duration(milliseconds: 300));

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? res.data['error'] ?? 'Error verifying OTP',
          );
        }
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'verifyOtp',
        errorCode: 'Verify OTP Error',
      );
    } finally {
      _setLoaders(state.copyWith(isVerfiyingOtp: false));
    }
  }

  Future<void> getOtp() async {
    _setLoaders(state.copyWith(isGettingOtp: true));

    try {
      final queryParameters = {
        "limit": 10,
      };

      final res = await _repo.getOtp(
        queryParameters: queryParameters,
      );

      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        HiveStorage.accessToken = parsed.data?.token ?? '';
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('getOtp');
      } else {
        log.d(res.message ?? 'Get OTP failed');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'gettingOtp',
        errorCode: 'Getting OTP Error',
      );
    } finally {
      _setLoaders(state.copyWith(isGettingOtp: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  PASSWORD (RESET & FORGOT)
  /// ----------------------------------------------------------------------------
  Future<void> forgotPassword(
    BuildContext context, {
    required String phone,
  }) async {
    _setLoaders(state.copyWith(isForgotPassLoading: true));

    try {
      final body = {"phone": phone};
      final res = await _repo.forgotPassword(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );

        _logEvent('ForgotPassword');
        HelperFunctions.closeBottomSheetLoader();
        _navigateToNamedPage(Routes.resetPasswordScreen);
      } else {
        final message =
            res.message ?? res.data?['error'] ?? "Something went wrong.";
        log.d("Forgot password failed: $message");

        HelperFunctions.closeBottomSheetLoader();
        state = state.copyWith(errorMessage: message);

        showMessageDialog(message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'ForgotPassword',
        errorCode: 'Forgot Password Error',
      );
      HelperFunctions.closeBottomSheetLoader();
      showMessageDialog("An unexpected error occurred. Please try again.");
    } finally {
      _setLoaders(state.copyWith(isForgotPassLoading: false));
    }
  }

  Future<void> resetPassword(
    BuildContext context, {
    required String phone,
    required String code,
    required String password,
    required String confirmPassword,
  }) async {
    _setLoaders(state.copyWith(isResettingPassword: true));

    try {
      final body = {
        "phone": phone,
        "code": code,
        "password": password,
        "confirmPassword": confirmPassword,
      };

      final res = await _repo.sendResetPassword(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );

        _logEvent('resetPassword');
        _navigateOffNamedPage(Routes.loginMainScreen);
        ToastNotification.showSimpleNotification(
          title: "Password reset successful. Please log in.",
        );
      } else {
        final message =
            res.message ?? res.data?['error'] ?? "Unable to reset password.";
        log.d("Reset password failed: $message");
        showMessageDialog(message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'resetPassword',
        errorCode: 'Reset Password Error',
      );
      showMessageDialog("An unexpected error occurred. Please try again.");
    } finally {
      _setLoaders(state.copyWith(isResettingPassword: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  UPDATE PROFILE DATA
  /// ----------------------------------------------------------------------------

  Future<void> updateName(
    BuildContext context, {
    required String name,
  }) async {
    _setLoaders(state.copyWith(isUpdatingName: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "name": name,
      };
      final res = await _repo.updateName(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateName');
        // _navigateToNamedPage(Routes.dobSelectionScreen);

        log.d(res.message ?? 'Name updated successfully');
      } else {
        log.d(res.message ?? 'Update name failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error updating name');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating name',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateName',
          errorCode: 'Update Name Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingName: false));
    }
  }

  Future<void> updateDOB(
    BuildContext context, {
    required String dateOfBirth,
  }) async {
    _setLoaders(state.copyWith(isUpdatingDOB: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "dateOfBirth": dateOfBirth, //"2000-01-01"
      };
      final res = await _repo.updateDOB(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateDOB');
        // _navigateToNamedPage(Routes.essentialSelectionScreen);

        log.d(res.message ?? 'Date Of Birth updated successfully');
      } else {
        log.d(res.message ?? 'Update DOB failed');
        final message = (res.message ??
            res.data['error'] ??
            'Error updating date of birth');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating date of birth',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateDOB',
          errorCode: 'Update DOB Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingDOB: false));
    }
  }

  Future<void> updateHOE(
    BuildContext context, {
    required String education,
    required String height,
    required String occupation,
  }) async {
    _setLoaders(state.copyWith(isUpdatingHOE: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "education": education,
        "height": height, // e.g., "4’10”"
        "occupation": occupation, // e.g., "Mechanical Engineer"
      };
      final res = await _repo.updateHOE(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateHOE');
        // _navigateToNamedPage(Routes.genderSelectionScreen);
        log.d(res.message ?? 'Education updated successfully');
      } else {
        log.d(res.message ?? 'Update HOE failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error updating education');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating education',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateHOE',
          errorCode: 'Update HOE Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingHOE: false));
    }
  }

  Future<void> updateGender({
    required String gender,
    required bool showGenderOnProfile,
  }) async {
    _setLoaders(state.copyWith(isUpdatingGender: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "gender": gender,
        "showGenderOnProfile": showGenderOnProfile, // e.g. true
      };
      log.d('Gender Body $body');
      final res = await _repo.updateGender(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateGender');
        // _navigateToNamedPage(Routes.uploadPictureScreen);

        log.d(res.message ?? 'Gender updated successfully');
      } else {
        log.d(res.message ?? 'Update Gender failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error updating gender');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // showNewCustomDialog(
        //   res.message ?? 'Error updating gender',
        // );
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateGender',
          errorCode: 'Update Gender Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingGender: false));
    }
  }

  Future<void> uploadImage(
    BuildContext context, {
    required XFile imageFile,
  }) async {
    _setLoaders(state.copyWith(isUploadingImage: true));

    try {
      final userId = HiveStorage.userId;
      if (userId == null) {
        throw Exception("User ID not found in local storage.");
      }

      final fileUploadResponse = await AppWriteServices.uploadFileWithPicker(
        bucketId: ApiConstants.profileBucketId,
        userId: userId,
      );

      if (fileUploadResponse != null && fileUploadResponse["\$id"] != null) {
        final fileId = fileUploadResponse["\$id"];

        // Build the CreateImageRequestModel list
        final imageRequest = CreateImageRequestModel(
          userId: userId,
          fileId: fileId,
        );

        if (context.mounted) {
          await createImage(
            context,
            images: [imageRequest],
          );
        }
        final parsed = ResponseModel(
          message: "Image uploaded successfully",
          data: fileUploadResponse,
        );

        state = state.copyWith(
          responseModel: parsed,
          successMessage: 'Image uploaded successfully',
        );
        _logEvent('uploadImage');

        // _navigateToNamedPage(Routes.continueGetStartedScreen);
      } else {
        state = state.copyWith(
          errorMessage: 'Error uploading image. Please try again.',
        );
        await Future.delayed(const Duration(milliseconds: 300));

        if (context.mounted) {
          showNewCustomDialog(
            'Error uploading image. Please try again.',
          );
        }
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'uploadImage',
        errorCode: 'Upload Image Error',
      );
    } finally {
      _setLoaders(state.copyWith(isUploadingImage: false));
    }
  }

  Future<void> fetchImages() async {
    _setLoaders(state.copyWith(isFetchingImage: true));

    try {
      final queryParameters = {
        "userId": HiveStorage.userId,
      };

      final res = await _repo.fetchImages(queryParameters: queryParameters);

      if (res.isSuccessful && res.data != null) {
        final parsed = ImageModelResponse.fromJson(
          Map<String, dynamic>.from(res.data),
        );

        state = state.copyWith(
          imageModelResponse: parsed,
          successMessage: res.message,
        );
        _logEvent('fetchImages');
      } else {
        log.d(res.message ?? 'Fetch images failed');

        final message = (res.message ?? 'Error fetching images');
        showMessageDialog(message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchImages',
        errorCode: 'Fetch Images Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingImage: false));
    }
  }

  Future<void> createImage(
    BuildContext context, {
    required List<CreateImageRequestModel> images,
  }) async {
    _setLoaders(state.copyWith(isCreatingImage: true));

    try {
      // Convert the list of models to JSON for the API request
      final body = images.map((img) => img.toJson()).toList();

      final res = await _repo.createImage(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('createImage');

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Images uploaded successfully',
          );
        }
        fetchImages();
      } else {
        log.d(res.message ?? 'Image upload failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error uploading images');
        state = state.copyWith(errorMessage: message);
        // await Future.delayed(const Duration(milliseconds: 300));
        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error uploading images',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'createImage',
        errorCode: 'Create Image Error',
      );
    } finally {
      _setLoaders(state.copyWith(isCreatingImage: false));
    }
  }

  Future<void> updateImage(
    BuildContext context, {
    required List<CreateImageRequestModel> images,
  }) async {
    _setLoaders(state.copyWith(isUpdatingImage: true));

    try {
      // Convert the list of models to JSON for the API request
      final body = images.map((img) => img.toJson()).toList();

      final res = await _repo.updateImage(body: body);

      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateImage');

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Images uploaded successfully',
          );
        }
        fetchImages();
      } else {
        log.d(res.message ?? 'Image upload failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error uploading images');
        state = state.copyWith(errorMessage: message);
        // await Future.delayed(const Duration(milliseconds: 300));
        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error uploading images',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'updateImage',
        errorCode: 'Update Image Error',
      );
    } finally {
      _setLoaders(state.copyWith(isUpdatingImage: false));
    }
  }

  Future<void> deleteImage(
    BuildContext context, {
    required String docId,
  }) async {
    _setLoaders(state.copyWith(isDeletingImage: true));

    try {
      final body = {
        "docId": docId,
      };
      final res = await _repo.deleteImage(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('deleteImage');
        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Image deleted successfully',
          );
        }
        fetchImages();
      } else {
        log.d(res.message ?? 'Delete image failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error deleting image');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        await Future.delayed(Duration(milliseconds: 300));

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Error deleting image',
          );
        }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'deleteImage',
          errorCode: 'Delete Image Error');
    } finally {
      _setLoaders(state.copyWith(isDeletingImage: false));
    }
  }

  Future<void> updateGenderPreference(
    BuildContext context, {
    required String genderPreference,
  }) async {
    _setLoaders(state.copyWith(isUpdatingGenderPreference: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "genderPreference":
            genderPreference, //'Men', 'Women', 'Non-binary', 'Open to all', 'Prefer not to say'
      };
      final res = await _repo.updateGenderPreference(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateGenderPreference');
        _navigateToNamedPage(Routes.religionSelectionScreen);
        log.d(res.message ?? 'Gender Preference updated successfully');
      } else {
        log.d(res.message ?? 'Update gender preference failed');
        final message = (res.message ??
            res.data['error'] ??
            'Error updating gender preference');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating gender preference',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateGenderPreference',
          errorCode: 'Update Gender Preference Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingGenderPreference: false));
    }
  }

  Future<void> updateReligion(
    BuildContext context, {
    required String religion,
  }) async {
    _setLoaders(state.copyWith(isUpdatingReligion: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "religion": religion, // e.g., "Christianity", "Islam", "Hinduism", etc.
      };
      final res = await _repo.updateReligion(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateReligion');
        _navigateToNamedPage(Routes.alcoholSelectionScreen);
        log.d(res.message ?? 'Religion updated successfully');
      } else {
        log.d(res.message ?? 'Update religion failed');
        final message =
            (res.message ?? res.data['error'] ?? ' Error updating religion');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating religion',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateReligion',
          errorCode: 'Update Religion Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingReligion: false));
    }
  }

  Future<void> updateEthnicity(
    BuildContext context, {
    required String ethnicity,
  }) async {
    _setLoaders(state.copyWith(isUpdatingEthnicity: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "ethnicity":
            ethnicity, // e.g., 'White', 'Western Asians', 'African Americans', etc.
      };
      final res = await _repo.updateEthnicity(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateEthnicity');
        log.d(res.message ?? 'Ethnicity updated successfully');
      } else {
        log.d(res.message ?? 'Update ethnicity failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error updating ethnicity');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating ethnicity',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateEthnicity',
          errorCode: 'Update Ethnicity Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingEthnicity: false));
    }
  }

  Future<void> updateDrinkingSmoking(
    BuildContext context, {
    required String drinking,
    required String smoking,
  }) async {
    _setLoaders(state.copyWith(isUpdatingDrinkingSmoking: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "drinking": drinking, //'Yes', 'Occasionally', 'No'
        "smoking": smoking, //'Yes', 'Occasionally', 'No'
      };
      final res = await _repo.updateDrinkingSmoking(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateDrinkingSmoking');
        _navigateToNamedPage(Routes.relationshipSelectionScreen);
        log.d(res.message ?? 'Drinking/Smoking updated successfully');
      } else {
        log.d(res.message ?? 'Update drinking/smoking failed');
        // Delay toast to ensure widget tree stabilizes
        await Future.delayed(Duration(milliseconds: 300));

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Error updating drinking/smoking',
          );
        }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateDrinkingSmoking',
          errorCode: 'Update Drinking/Smoking Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingDrinkingSmoking: false));
    }
  }

  Future<void> updateRelationshipIntention(
    BuildContext context, {
    required String relationshipIntention,
  }) async {
    _setLoaders(state.copyWith(isUpdatingRelationshipIntention: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "relationshipIntention":
            relationshipIntention, // e.g. Serious Relationship', 'Casual Dating', 'Friendship Only'
      };
      final res = await _repo.updateRelationshipIntention(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateRelationshipIntention');
        _navigateToNamedPage(Routes.interestSelectionScreen);
        log.d(res.message ?? 'Relationship intention updated successfully');
      } else {
        log.d(res.message ?? 'Update relationship intention failed');
        final message = (res.message ??
            res.data['error'] ??
            'Error updating relationship intention');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating relationship intention',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateRelationshipIntention',
          errorCode: 'Update Relationship Intention Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingRelationshipIntention: false));
    }
  }

  Future<void> updateInterest(
    BuildContext context, {
    required List<String> interests,
  }) async {
    _setLoaders(state.copyWith(isUpdatingInterest: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "interests": interests, // e.g. ['Traveling', 'Reading']
      };
      final res = await _repo.updateInterest(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateInterest');
        _navigateToNamedPage(Routes.ageDistancePrefScreen);
        log.d(res.message ?? 'Interest updated successfully');
      } else {
        log.d(res.message ?? 'Update interest failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error updating interest');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating interest',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateInterest',
          errorCode: 'Update Interest Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingInterest: false));
    }
  }

  Future<void> updateAgeRangeDistance(
    BuildContext context, {
    required int maxDistance,
    required List<int> ageRange,
    required int minAge,
    required int maxAge,
  }) async {
    _setLoaders(state.copyWith(isUpdatingAgeRangeDistance: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "ageRange": ageRange,
        "maxDistance": maxDistance, //e.g. 100
      };
      final res = await _repo.updateAgeRangeDistance(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateAgeRangeDistance');
        _navigateToNamedPage(Routes.profileKnowMoreScreen);

        log.d(res.message ?? 'Age range/distance updated successfully');
      } else {
        log.d(res.message ?? 'Update age range/distance failed');
        final message = (res.message ??
            res.data['error'] ??
            ' Error updating age range/distance');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating age range/distance',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateAgeRangeDistance',
          errorCode: 'Update Age Range/Distance Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingAgeRangeDistance: false));
    }
  }

  Future<void> updateBio(
    BuildContext context, {
    required String bio,
  }) async {
    _setLoaders(state.copyWith(isUpdatingBio: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "bio": bio,
      };
      final res = await _repo.updateBio(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateBio');

        Get.back();
        log.d(res.message ?? 'Bio updated successfully');

        final notifier = ref.read(profileViewModelProvider.notifier);
        notifier.fetchProfile();
      } else {
        log.d(res.message ?? 'Update bio failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error updating bio');
        state = state.copyWith(errorMessage: message);
        // Delay toast to ensure widget tree stabilizes
        // await Future.delayed(Duration(milliseconds: 300));

        // if (context.mounted) {
        //   showNewCustomDialog(
        //     res.message ?? 'Error updating bio',
        //   );
        // }
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateBio',
          errorCode: 'Update Bio Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingBio: false));
    }
  }

  Future<void> updateLocation({
    required double lat,
    required double long,
    required String address,
    required String postalCode,
    required String city,
    required String country,
  }) async {
    _setLoaders(state.copyWith(isUpdatingLocation: true));

    try {
      loadingBottomSHeet(
        state.copyWith(isUpdatingLocation: true),
        "Setting Location",
        "Please hold while we set your location",
      );

      final body = {
        "userId": HiveStorage.userId,
        "geoLocation": [lat, long],
        "address": address, //e.g. "1 cole street",
        "postalCode": postalCode, //e.g. "123 345",
        "city": city, //e.g. "Ikoyi",
        "country": country, //e.g. "Nigeria"
      };

      final res = await _repo.updateLocation(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updateLocation');
        _setLoaders(
            state.copyWith(successMessage: 'Location Updated Successfully'));
      } else {
        log.d(res.message ?? 'Update location failed');

        closeModal(1);
        final message =
            (res.message ?? res.data['error'] ?? ' Error updating location');
        state = state.copyWith(errorMessage: message);
        _setLoaders(state.copyWith(errorMessage: message));
        showMessageDialog(message);
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateLocation',
          errorCode: 'Update Location Error');
    } finally {
      _setLoaders(state.copyWith(isUpdatingLocation: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  PROMPTS (CREATE, DELETE, FETCH & UPDATE)
  /// ----------------------------------------------------------------------------
  Future<void> fetchPrompts() async {
    _setLoaders(state.copyWith(isFetchingPrompts: true));
    try {
      final queryParameters = {
        "userId": HiveStorage.userId,
      };
      final res = await _repo.fetchPrompts(queryParameters: queryParameters);

      if (res.isSuccessful && res.data != null) {
        final parsed = PromptModelResponse.fromJson(
          Map<String, dynamic>.from(res.data),
        );

        state = state.copyWith(
          promptModelResponse: parsed,
          successMessage: res.message,
        );
        _logEvent('fetchPrompts');
      } else {
        log.d(res.message ?? 'Fetch prompts failed');

        final message = (res.message ?? 'Error fetching prompts');
        showMessageDialog(message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchPrompts',
        errorCode: 'Fetch Prompts Error',
      );
    } finally {
      _setLoaders(state.copyWith(isFetchingPrompts: false));
    }
  }

  Future<bool> createPrompt(
    BuildContext context, {
    required String section,
    required String question,
    required String answer,
  }) async {
    _setLoaders(state.copyWith(isCreatingPrompt: true));

    try {
      final body = [
        {
          "userId": HiveStorage.userId,
          "section": section,
          "promptQuestion": question,
          "promptAnswer": answer,
        }
      ];

      final res = await _repo.createPrompts(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('createPrompt');
        fetchPrompts();
        return true;
      } else {
        log.d(res.message ?? 'Prompt creation failed');
        await Future.delayed(Duration(milliseconds: 300));
        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Error creating prompt',
          );
        }
      }
      return false;
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'createPrompt',
        errorCode: 'Create Prompt Error',
      );
      return false;
    } finally {
      _setLoaders(state.copyWith(isCreatingPrompt: false));
    }
  }

  Future<bool> updatePrompt(
    BuildContext context, {
    required String promptId,
    required String question,
    required String answer,
  }) async {
    _setLoaders(state.copyWith(isUpdatingPrompt: true));

    try {
      final body = [
        {
          "userId": HiveStorage.userId,
          "promptId": promptId,
          "promptQuestion": question,
          "promptAnswer": answer,
        }
      ];

      final res = await _repo.updatePrompts(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('updatePrompt');

        fetchPrompts();
        return true;
      } else {
        log.d(res.message ?? 'Update prompt failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error updating prompt');
        state = state.copyWith(errorMessage: message);
        await Future.delayed(Duration(milliseconds: 300));
        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Error updating prompt',
          );
        }
      }
      return false;
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'updatePrompt',
        errorCode: 'Update Prompt Error',
      );
      return false;
    } finally {
      _setLoaders(state.copyWith(isUpdatingPrompt: false));
    }
  }

  Future<void> deletePrompt(
    BuildContext context, {
    required String promptId,
  }) async {
    _setLoaders(state.copyWith(isDeletingPrompt: true));

    try {
      final body = {
        "userId": HiveStorage.userId,
        "promptId": promptId,
      };

      final res = await _repo.deletePrompt(body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(
          responseModel: parsed,
          successMessage: res.message,
        );
        _logEvent('deletePrompt');

        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Prompt deleted successfully',
          );
        }
      } else {
        log.d(res.message ?? 'Delete prompt failed');
        final message =
            (res.message ?? res.data['error'] ?? 'Error deleting prompt');
        state = state.copyWith(errorMessage: message);
        await Future.delayed(Duration(milliseconds: 300));
        if (context.mounted) {
          showNewCustomDialog(
            res.message ?? 'Error deleting prompt',
          );
        }
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'deletePrompt',
        errorCode: 'Delete Prompt Error',
      );
    } finally {
      _setLoaders(state.copyWith(isDeletingPrompt: false));
    }
  }

  /// ----------------------------------------------------------------------------
  ///  SOCIAL AUTH
  /// ----------------------------------------------------------------------------

  Future<void> oAuth({
    required String sessionId,
    required String userId,
    required String email,
    required String name,
  }) async {
    _setLoaders(state.copyWith(isLoadingSocialAuth: true));

    try {
      state.uiHandler?.showLoader(
        "Authenticating",
        "Validating your credentials...",
      );

      final body = {
        "sessionId": sessionId,
        "userId": userId,
        "email": email,
        "name": name,
      };

      final res = await ref.read(authRepoProvider).oAuth(body: body);

      if (res.isSuccessful) {
        final parsed = AuthResponse.fromJson(
          Map<String, dynamic>.from(res.data),
        );

        state = state.copyWith(
          authInfo: parsed,
          successMessage: res.message,
        );

        HiveStorage.accessToken = parsed.data?.token ?? '';
        HiveStorage.userId = parsed.data?.userId;
        HiveStorage.userEmail = parsed.data?.email;

        WidgetsBinding.instance.addPostFrameCallback((_) async {
          await Future.delayed(const Duration(milliseconds: 100));

          if (parsed.data?.isNewAccount == true) {
            _navigateOffNamedPage(
              Routes.notificationPermissionScreen,
              arguments: true,
            );
          } else {
            _navigateAfterOnboarding();
            _logEvent('oAuthLogin');
          }
        });
      } else {
        final message =
            (res.message ?? res.data?['error'] ?? "Authentication failed.");

        state = state.copyWith(errorMessage: message);
        showMessageDialog(message);
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'oAuthLogin',
        errorCode: 'OAuth Error',
      );

      showMessageDialog("An unexpected error occurred.");
    } finally {
      _setLoaders(state.copyWith(isLoadingSocialAuth: false));
    }
  }
  // Future<void> oAuth({
  //   required String sessionId,
  //   required String userId,
  //   required String email,
  //   required String name,
  // }) async {
  //   _setLoaders(state.copyWith(isLoadingSocialAuth: true));

  //   try {
  //     final body = {
  //       "sessionId": sessionId,
  //       "userId": userId,
  //       "email": email,
  //       "name": name,
  //     };
  //     state.uiHandler?.showLoader(
  //       "Authenticating",
  //       "Please wait while we validate your credentials",
  //     );
  //     state = state.copyWith(isLoadingSocialAuth: true);

  //     final res = await ref.read(authRepoProvider).oAuth(body: body);
  //     if (res.isSuccessful) {
  //       final parsed =
  //           AuthResponse.fromJson(Map<String, dynamic>.from(res.data));
  //       state = state.copyWith(
  //         authInfo: parsed,
  //         successMessage: res.message,
  //       );

  //       HiveStorage.accessToken = parsed.data?.token ?? '';
  //       HiveStorage.userId = parsed.data?.userId;
  //       HiveStorage.userEmail = parsed.data?.email;
  //       WidgetsBinding.instance.addPostFrameCallback((_) async {
  //         // Give system time to close Chrome Custom Tab
  //         await Future.delayed(const Duration(milliseconds: 100));

  //         if (parsed.data?.isNewAccount == true) {
  //           _navigateOffNamedPage(
  //             Routes.notificationPermissionScreen,
  //             arguments: true,
  //           );
  //         } else {
  //           _navigateAfterOnboarding();
  //           _logEvent('oAuthLogin');
  //         }
  //       });
  //     } else {
  //       final message = (res.message ?? res.data['error']);
  //       state = state.copyWith(errorMessage: message);
  //       showMessageDialog(
  //         res.message ?? "Operation failed, try again.",
  //       );
  //     }
  //   } catch (e, s) {
  //     LoggerService.logError(
  //       error: e,
  //       stackTrace: s,
  //       reason: 'oAuthLogin',
  //       errorCode: 'OAuth Error',
  //     );
  //   } finally {
  //     _setLoaders(state.copyWith(isLoadingSocialAuth: false));
  //   }
  // }
}
