import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/profile/data/repo/insight_repository.dart';

final insightRepoProvider = Provider<InsightRepositoryImpl>((ref) {
  return InsightRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class InsightRepositoryImpl implements InsightRepository {
  final ApiService apiService;
  const InsightRepositoryImpl({
    required this.apiService,
  });

  @override
  Future<ApiResponse> fetchProfileStats({
    required String userId,
  }) {
    final url = "${Endpoints.profileEndpoint}/$userId";
    return apiService.getData(
      url,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> fetchChatStats({
    required String userId,
  }) {
    final url = "${Endpoints.statsEndpoint}/$userId/chat";
    return apiService.getData(
      url,
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> fetchMatchStats({
    required String userId,
  }) {
    final url = "${Endpoints.matchStatsEndpoint}/$userId/match";
    return apiService.getData(
      url,
      hasHeader: true,
    );
  }
}
