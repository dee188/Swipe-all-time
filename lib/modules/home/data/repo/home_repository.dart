import 'package:swipe/cores/services/api_response.dart';

abstract class HomeRepository {
  // ─────────────── HOME FEED AND LIKE ───────────────
  Future<ApiResponse> like({
    required Map<String, dynamic> body,
  });

  Future<ApiResponse> fetchHomeFeed({
    required Map<String, dynamic> queryParameter,
  });
}
