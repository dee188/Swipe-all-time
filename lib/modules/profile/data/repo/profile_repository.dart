import 'package:swipe/cores/services/api_response.dart';

/// Contract for all authentication, profile, preferences, and audio-related API operations.
abstract class ProfileRepository {
  // ---------------------------
  // SETTINGS
  // ---------------------------
  Future<ApiResponse> fetchSettings({
    required Map<String, dynamic> queryParameter,
  });

  Future<ApiResponse> updateSettings({
    required Map<String, dynamic> body,
  });

  // ---------------------------
  // PROFILE
  // ---------------------------
  Future<ApiResponse> updateLocation({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> updateBio({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> fetchProfile({
    required Map<String, dynamic> queryParameter,
  });

  Future<ApiResponse> patchProfile({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> changePassword({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> deleteAccount({
    required Map<String, dynamic> body,
  });

  // ---------------------------
  // PREFERENCE
  // ---------------------------
  Future<ApiResponse> fetchPreferences({
    required Map<String, dynamic> queryParameter,
  });

  Future<ApiResponse> patchPreferences({
    required Map<String, dynamic> body,
  });

  // ---------------------------
  // NOTIFICATIONS
  // ---------------------------
  Future<ApiResponse> fetchNotifications({
    required Map<String, dynamic> queryParameter,
  });

  Future<ApiResponse> patchNotification({
    required Map<String, dynamic> body,
  });

  // ---------------------------
  // AUDIOS
  // ---------------------------
  Future<ApiResponse> fetchAudios({
    required Map<String, dynamic> queryParameter,
  });

  Future<ApiResponse> createAudio({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> updateAudio({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> deleteAudio({
    required Map<String, dynamic> body,
  });

// ---------------------------
  // PLANS
  // ---------------------------
  Future<ApiResponse> fetchPlans();

  // ---------------------------
  // UPLOAD VERIFICATION
  // ---------------------------
  Future<ApiResponse> uploadVerification({
    required Map<String, dynamic> body,
  });
}
