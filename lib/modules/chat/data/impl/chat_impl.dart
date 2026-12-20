import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/chat/data/repo/chat_repo.dart';

final chatRepoProvider = Provider<ChatsRepositoryImpl>((ref) {
  return ChatsRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class ChatsRepositoryImpl implements ChatsRepository {
  final ApiService apiService;
  const ChatsRepositoryImpl({required this.apiService});

  // POST /like
  @override
  Future<ApiResponse> like({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.likeEndpoint,
      hasHeader: true,
      body: body,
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
