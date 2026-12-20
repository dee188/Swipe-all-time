import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/matches/data/repo/match_repo.dart';

final matchesRepoProvider = Provider<MatchesRepositoryImpl>((ref) {
  return MatchesRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class MatchesRepositoryImpl implements MatchesRepository {
  final ApiService apiService;
  const MatchesRepositoryImpl({required this.apiService});

  // GET /matches
  @override
  Future<ApiResponse> getMatches({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.matchesEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  // GET /conversations
  @override
  Future<ApiResponse> getConversations({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.conversationEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  // GET /fetchMessages
  @override
  Future<ApiResponse> fetchMessages({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.messageEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  // POST /reportUser
  @override
  Future<ApiResponse> reportUser({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.reportUserEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  // POST /sendMessages
  @override
  Future<ApiResponse> sendMessage({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.messageEndpoint,
      hasHeader: true,
      body: body,
    );
  }
}
