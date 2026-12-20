import 'package:swipe/cores/services/api_response.dart';

abstract class InsightRepository {
  Future<ApiResponse> fetchProfileStats({
    required String userId,
  });

  Future<ApiResponse> fetchChatStats({
    required String userId,
  });

  Future<ApiResponse> fetchMatchStats({
    required String userId,
  });
}
