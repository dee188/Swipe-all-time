import 'package:swipe/cores/services/api_response.dart';

/// Contract for all Chats & Chats endpoints.
abstract class ChatsRepository {
  // ─────────────── MATCHES ───────────────
  Future<ApiResponse> like({
    required Map<String, dynamic> body,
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
}
