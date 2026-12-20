import 'package:swipe/cores/services/api_response.dart';

/// Contract for all authentication and profile-related API operations.
abstract class AuthRepository {
  // ──────────────────────── AUTHENTICATION ──────────────────────────

  /// Handles system-level authentication logic.
  Future<ApiResponse> sysAuth({
    required Map<String, dynamic> body,
  });

  /// Registers a new user account.
  Future<ApiResponse> createAccount({
    required Map<String, dynamic> body,
  });

  /// Logs in a user with credentials.
  Future<ApiResponse> login({
    required Map<String, dynamic> body,
  });

  /// Handles 2-factor authentication verification.
  Future<ApiResponse> oAuth({
    required Map<String, dynamic> body,
  });

  // ────────────────────────── EMAIL / PASSWORD ─────────────────────────

  /// Updates user email.
  Future<ApiResponse> updateEmail({
    required Map<String, dynamic> body,
  });

  /// Sends a password reset OTP to user.
  Future<ApiResponse> forgotPassword({
    required Map<String, dynamic> body,
  });

  /// Submits a password reset request with OTP.
  Future<ApiResponse> sendResetPassword({
    required Map<String, dynamic> body,
  });

  /// Verifies a submitted password reset OTP.
  Future<ApiResponse> verifyResetPassword({
    required Map<String, dynamic> body,
  });

  // ─────────────────────────── OTP HANDLING ─────────────────────────────

  /// Sends a one-time password (OTP) to the user.
  Future<ApiResponse> sendOtp({
    required Map<String, dynamic> body,
  });

  /// Verifies a received OTP.
  Future<ApiResponse> verifyOtp({
    required Map<String, dynamic> body,
  });

  /// Retrieves one-time passwords (if applicable).
  Future<ApiResponse> getOtp({
    required Map<String, dynamic> queryParameters,
  });

  // ──────────────────────── PROFILE UPDATES ─────────────────────────────

  /// Updates the user's name.
  Future<ApiResponse> updateName({
    required Map<String, dynamic> body,
  });

  /// Updates the user's date of birth.
  Future<ApiResponse> updateDOB({
    required Map<String, dynamic> body,
  });

  /// Updates the user's highest level of education.
  Future<ApiResponse> updateHOE({
    required Map<String, dynamic> body,
  });

  /// Updates the user's gender.
  Future<ApiResponse> updateGender({
    required Map<String, dynamic> body,
  });

  /// Updates the user's images.
  Future<ApiResponse> uploadImage({
    required Map<String, dynamic> body,
  });

  /// Updates the user's gender preferences.
  Future<ApiResponse> updateGenderPreference({
    required Map<String, dynamic> body,
  });

  /// Updates the user's religion.
  Future<ApiResponse> updateReligion({
    required Map<String, dynamic> body,
  });

  /// Update Ethnicity.
  Future<ApiResponse> updateEthnicity({
    required Map<String, dynamic> body,
  });

  /// Updates the user's drinking and smoking habits.
  Future<ApiResponse> updateDrinkingSmoking({
    required Map<String, dynamic> body,
  });

  /// Updates the user's relationship intentions.
  Future<ApiResponse> updateRelationshipIntention({
    required Map<String, dynamic> body,
  });

  /// Updates the user's interests.
  Future<ApiResponse> updateInterest({
    required Map<String, dynamic> body,
  });

  /// Updates the user's preferred age range and distance.
  Future<ApiResponse> updateAgeRangeDistance({
    required Map<String, dynamic> body,
  });

  /// Updates the user's biography.
  Future<ApiResponse> updateBio({
    required Map<String, dynamic> body,
  });

  /// Updates the user's location.
  Future<ApiResponse> updateLocation({
    required Map<String, dynamic> body,
  });

  // ─────────────────────────── IMAGES LINKS ────────────────────────────

  /// Fetches a list of uploaded images for the user.
  Future<ApiResponse> fetchImages({
    required Map<String, dynamic> queryParameters,
  });

  /// Creates/upload new image entries.
  Future<ApiResponse> createImage({
    required List<Map<String, dynamic>> body,
  });

  /// Updates existing image metadata or file references.
  Future<ApiResponse> updateImage({
    required List<Map<String, dynamic>> body,
  });

  /// Deletes a specific image or list of images.
  Future<ApiResponse> deleteImage({
    required Map<String, dynamic> body,
  });

  // ─────────────────────────── SOCIAL LINKS ────────────────────────────

  /// Retrieves user's connected social links.
  Future<ApiResponse> getSocialLinks({
    required Map<String, dynamic> queryParameters,
  });

  /// Updates user's social links.
  Future<ApiResponse> updateSocialLinks({
    required Map<String, dynamic> body,
  });

  // ────────────────────────── ACCOUNT DELETION ─────────────────────────

  /// Marks the user's account for deletion.
  Future<ApiResponse> deleteAccount({
    required Map<String, dynamic> body,
  });

  // ─────────────────────────── PROMPTS (PROFILE Q&A) ──────────────────────────

  /// Retrieves profile prompts (e.g., icebreakers, questions).
  Future<ApiResponse> fetchPrompts({
    required Map<String, dynamic> queryParameters,
  });

  /// Saves new prompt answers for the user.
  Future<ApiResponse> createPrompts({
    required List<Map<String, dynamic>> body,
  });

  /// Updates existing prompt answers for the user.
  Future<ApiResponse> updatePrompts({
    required List<Map<String, dynamic>> body,
  });

  /// Delete existing prompt answers for the user.
  Future<ApiResponse> deletePrompt({
    required Map<String, dynamic> body,
  });
}
