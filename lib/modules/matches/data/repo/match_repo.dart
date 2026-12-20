import 'package:swipe/cores/services/api_response.dart';

/// Contract for all Matches & Chats endpoints.
abstract class MatchesRepository {
  Future<ApiResponse> getMatches({
    required Map<String, dynamic> queryParameters,
  });

  // ───────────── CONVERSATIONS ───────────
  Future<ApiResponse> getConversations({
    required Map<String, dynamic> queryParameters,
  });

  // ─────────────── MESSAGES ──────────────
  Future<ApiResponse> fetchMessages({
    required Map<String, dynamic> queryParameters,
  });

  Future<ApiResponse> sendMessage({
    required Map<String, dynamic> body,
  });

  // ─────────────── REPORT USER ──────────────
  Future<ApiResponse> reportUser({
    required Map<String, dynamic> body,
  });
}
