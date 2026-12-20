import 'package:swipe/cores/services/api_response.dart';

/// Contract for managing stories.
abstract class StoriesRepository {
  /// Post/create a story.
  Future<ApiResponse> postStories({
    required Map<String, dynamic> body,
  });

  /// Delete an existing story.
  Future<ApiResponse> deleteStories({
    required String storyId,
  });

  /// Fetch matched stories for the user.
  Future<ApiResponse> getMatchedStories({
    required Map<String, dynamic> queryParameters,
  });

  /// Fetch viewers of a specific story.
  Future<ApiResponse> getViewers({
    required String storyId,
  });

  /// Mark a story as viewed.
  Future<ApiResponse> viewStory({
    required String storyId,
    required Map<String, dynamic> body,
  });

  /// Get my own stories.
  Future<ApiResponse> me();
}
