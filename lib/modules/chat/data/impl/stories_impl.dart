import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/chat/data/repo/stories_repo.dart';

final storiesRepoProvider = Provider<StoriesRepositoryImpl>((ref) {
  return StoriesRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class StoriesRepositoryImpl implements StoriesRepository {
  final ApiService apiService;
  const StoriesRepositoryImpl({required this.apiService});

  @override
  Future<ApiResponse> postStories({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.storiesEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> deleteStories({
    required String storyId,
  }) {
    return apiService.deleteData(
      '${Endpoints.storiesEndpoint}/$storyId',
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> getMatchedStories({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.storiesEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<ApiResponse> getViewers({
    required String storyId,
  }) {
    return apiService.getData(
      '${Endpoints.storiesEndpoint}/$storyId/viewers',
      hasHeader: true,
    );
  }

  @override
  Future<ApiResponse> viewStory({
    required String storyId,
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      '${Endpoints.storiesEndpoint}/$storyId/view',
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> me() {
    return apiService.getData(
      '${Endpoints.storiesEndpoint}/me',
      hasHeader: true,
    );
  }
}
