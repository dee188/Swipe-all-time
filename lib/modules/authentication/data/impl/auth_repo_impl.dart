// auth_repository_impl.dart
import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/authentication/data/repo/auth_repository.dart';

final authRepoProvider = Provider<AuthRepositoryImpl>((ref) {
  return AuthRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class AuthRepositoryImpl implements AuthRepository {
  final ApiService apiService;
  const AuthRepositoryImpl({
    required this.apiService,
  });

  // ————————————————————— Registration & Login —————————————————————
  @override
  Future<ApiResponse> sysAuth({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.sysAuth,
      body: body,
    );
  }

  @override
  Future<ApiResponse> createAccount({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.createAccount,
      body: body,
      isSysToken: true,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> updateEmail({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateEmail,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> login({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.login,
      body: body,
    );
  }

  // ————————————————————— 2-Factor / OTP —————————————————————
  @override
  Future<ApiResponse> oAuth({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.oAuth,
      body: body,
    );
  }

  @override
  Future<ApiResponse> sendOtp({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.sendOtp,
      body: body,
      isSysToken: true,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> verifyOtp({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.verifyOtp,
      body: body,
      isSysToken: true,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> getOtp({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.getOtp,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  // ————————————————————— Reset Password —————————————————————
  @override
  Future<ApiResponse> forgotPassword({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.forgotPassword,
      isSysToken: true,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> sendResetPassword({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.sendResetPassword,
      isSysToken: true,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> verifyResetPassword({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.verifyResetPassword,
      body: body,
    );
  }

  // ————————————————————— Profile —————————————————————
  @override
  Future<ApiResponse> updateName({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateName,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateDOB({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateDob,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateHOE({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateHoe,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateGender({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateGender,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> uploadImage({required Map<String, dynamic> body}) async {
    final formData = FormData.fromMap(body);

    return apiService.formData(
      Endpoints.uploadImage,
      body: formData,
      hasHeader: true,
      contentType: 'multipart/form-data',
    );
  }

  @override
  Future<ApiResponse> updateGenderPreference({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateGenderPreference,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateReligion({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateReligion,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateEthnicity({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updatedEthnicity,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateDrinkingSmoking({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateSd,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateRelationshipIntention({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateRelatnshpRetention,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateInterest({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateInterest,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateAgeRangeDistance({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateAgeRangeDistance,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateBio({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateBio,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateLocation({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.updateLocation,
      hasHeader: true,
      body: body,
    );
  }

  // ————————————————————— Images Links —————————————————————
  @override
  Future<ApiResponse> fetchImages({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.imagesEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<ApiResponse> createImage({
    required List<Map<String, dynamic>> body,
  }) {
    return apiService.postData(
      Endpoints.imagesEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateImage({
    required List<Map<String, dynamic>> body,
  }) {
    return apiService.patchData(
      Endpoints.imagesEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deleteImage({
    required Map<String, dynamic> body,
  }) {
    return apiService.deleteData(
      Endpoints.imagesEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  // ————————————————————— Social Links —————————————————————
  @override
  Future<ApiResponse> getSocialLinks({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.postData(
      Endpoints.getSocialLinks,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<ApiResponse> updateSocialLinks({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.updateSocialLinks,
      hasHeader: true,
      body: body,
    );
  }

  // ————————————————————— Account Deletion —————————————————————
  @override
  Future<ApiResponse> deleteAccount({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.deleteAccount,
      hasHeader: true,
      body: body,
    );
  }

  // ————————————————————— Prompts —————————————————————
  @override
  Future<ApiResponse> fetchPrompts({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.promptsEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<ApiResponse> createPrompts({
    required List<Map<String, dynamic>> body,
  }) {
    return apiService.postData(
      Endpoints.promptsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updatePrompts({
    required List<Map<String, dynamic>> body,
  }) {
    return apiService.patchData(
      Endpoints.promptsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deletePrompt({
    required Map<String, dynamic> body,
  }) {
    return apiService.deleteData(
      Endpoints.promptsEndpoint,
      hasHeader: true,
      body: body,
    );
  }
}
