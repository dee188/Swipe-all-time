// profile_repository_impl.dart
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/profile/data/repo/profile_repository.dart';

final profileRepoProvider = Provider<ProfileRepositoryImpl>((ref) {
  return ProfileRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class ProfileRepositoryImpl implements ProfileRepository {
  final ApiService apiService;
  const ProfileRepositoryImpl({
    required this.apiService,
  });

  // ---------------------------
  // SETTINGS
  // ---------------------------
  @override
  Future<ApiResponse> fetchSettings({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.settingsEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> updateSettings({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.settingsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  // ---------------------------
  // PROFILE
  // ---------------------------
  @override
  Future<ApiResponse> fetchProfile({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.profileEndpint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> patchProfile({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.profileEndpint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> changePassword({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.changePassword,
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

  @override
  Future<ApiResponse> deleteAccount({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.deleteAccount,
      hasHeader: true,
      body: body,
    );
  }

  // ---------------------------
  // NOTIFICATIONS
  // ---------------------------
  @override
  Future<ApiResponse> fetchNotifications({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.deviceEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> patchNotification({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.deviceEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  // ---------------------------
  // PREFERENCES
  // ---------------------------
  @override
  Future<ApiResponse> fetchPreferences({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.preferencesEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> patchPreferences({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.preferencesEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  // ---------------------------
  // AUDIOS
  // ---------------------------
  @override
  Future<ApiResponse> fetchAudios({
    required Map<String, dynamic> queryParameter,
  }) {
    return apiService.getData(
      Endpoints.audioEndpoint,
      hasHeader: true,
      queryParameters: queryParameter,
    );
  }

  @override
  Future<ApiResponse> createAudio({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.audioEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateAudio({
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      Endpoints.audioEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deleteAudio({
    required Map<String, dynamic> body,
  }) {
    return apiService.deleteData(
      Endpoints.audioEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  // ---------------------------
  // PLANS
  // ---------------------------
  @override
  Future<ApiResponse> fetchPlans() {
    return apiService.getData(
      Endpoints.plansEndpoint,
      hasHeader: true,
    );
  }

  // ---------------------------
  // UPLOAD VERIFICATION
  // ---------------------------
  @override
  Future<ApiResponse> uploadVerification({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.verificationEndpoint,
      hasHeader: true,
      body: body,
    );
  }
}
