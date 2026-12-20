import 'package:swipe/cores/services/api_response.dart';

/// Contract for therapist discovery/management + realtime tokens.
abstract class TherapistsRepository {
  // ───────────────────────── THERAPISTS ─────────────────────────

  /// Self Help Library
  Future<ApiResponse> selfHelpLibrary();

  /// Create/post a therapist (admin/internal flow).
  Future<ApiResponse> postTherapist({
    required Map<String, dynamic> body,
  });

  /// Discover therapists (listing + filters via query params).
  Future<ApiResponse> discoverTherapists();

  /// Get a therapist’s detailed data.
  Future<ApiResponse> getTherapistsData({
    required String therapistId,
  });

  /// Get therapist consultations.
  Future<ApiResponse> getConsultation({
    required String therapistId,
  });

  /// Book a therapist (client flow).
  Future<ApiResponse> bookTherapist({
    required Map<String, dynamic> body,
    required String therapistId,
  });

  /// Delete a therapist record.
  Future<ApiResponse> deleteTherapist({
    required Map<String, dynamic> queryParameters,
  });

  /// Toggle therapist live status.
  Future<ApiResponse> goLive({
    required String therapistId,
  });

  /// Update therapist profile/fields.
  Future<ApiResponse> updateTherapist({
    required String therapistId,
    required Map<String, dynamic> body,
  });

  // ─────────────────────────── OFFERS ───────────────────────────

  /// Get a therapist’s detailed data.
  Future<ApiResponse> getOffers({
    required String therapistId,
  });

  /// Create offers for a therapist.
  Future<ApiResponse> createOffers({
    required String therapistId,
    required Map<String, dynamic> body,
  });

  /// Update therapist offers.
  Future<ApiResponse> updateOffers({
    required String therapistId,
    required Map<String, dynamic> body,
  });

  /// Delete an offer by ID.
  Future<ApiResponse> deleteOffers({
    required String offerId,
  });

  // ─────────────────────────── AGORA ────────────────────────────

  /// Request an Agora chat token.
  Future<ApiResponse> getChatToken({
    required Map<String, dynamic> body,
  });

  /// Request an Agora video token.
  Future<ApiResponse> getVideoToken({
    required Map<String, dynamic> body,
  });
}
