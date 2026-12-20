import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/chat/data/impl/stories_impl.dart';
import 'package:swipe/modules/chat/domain/states/stories_state.dart';
import 'package:swipe/modules/home/data/model/matched_story_res.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/home/data/model/post_story_res.dart';
import 'package:swipe/modules/home/data/view_model/media_controller.dart';

final storiesViewModelProvider =
    NotifierProvider<StoriesViewModel, StoriesState>(
  StoriesViewModel.new,
);

class StoriesViewModel extends Notifier<StoriesState> {
  @override
  StoriesState build() => const StoriesState();

  StoriesRepositoryImpl get _repo => ref.read(storiesRepoProvider);

  void _set(StoriesState s) => state = s;
  void _toast(String message) =>
      ToastNotification.showSimpleNotification(title: message);

  // ───────────────────────── POST STORY ─────────────────────────
  Future<void> postStories({
    required MediaType mediaType,
    required String caption,
    String? mediaId,
  }) async {
    _set(state.copyWith(isPosting: true));
    try {
      final body = {
        'userId': HiveStorage.userId.toString(),
        'mediaType': mediaType.value, // 'text' or 'photo'
        'caption': caption,
        if (mediaId != null) 'mediaId': mediaId,
        // if (mediaType == MediaType.photo)
        // 'mediaurl':
        //     'https://fra.cloud.appwrite.io/v1/storage/buckets/68c707c90039f4108065/files/68f3a1db909d4ba6d196/view?project=6863ffb80023d0b615b0&mode=admin',
      };

      final res = await _repo.postStories(body: body);
      if (res.isSuccessful) {
        final parsed =
            PostStoryRes.fromJson(Map<String, dynamic>.from(res.data));
        _set(state.copyWith(postStoryRes: parsed));
        getMyStory();
        _toast(res.message ?? 'Story posted successfully');
      } else {
        _toast(res.message ?? 'Failed to post story');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'postStories',
        errorCode: 'Story Post Error',
      );
      _toast('Operation failed, please try again.');
    } finally {
      _set(state.copyWith(isPosting: false));
    }
  }

  // ───────────────────────── DELETE STORY ─────────────────────────
  Future<void> deleteStories({required String storyId}) async {
    _set(state.copyWith(isDeleting: true));
    try {
      final res = await _repo.deleteStories(storyId: storyId);
      if (res.isSuccessful) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        _set(state.copyWith(responseModel: parsed));
        getMyStory();
        _toast(res.message ?? 'Story deleted successfully');
      } else {
        _toast(res.message ?? 'Failed to delete story');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'deleteStories',
        errorCode: 'Story Delete Error',
      );
    } finally {
      _set(state.copyWith(isDeleting: false));
    }
  }

  // ───────────────────────── MATCHED STORIES ─────────────────────────
  Future<void> getMatchedStories() async {
    _set(state.copyWith(isFetchingMatched: true));
    try {
      final queryParameters = {
        'userId': HiveStorage.userId.toString(),
      };
      final res =
          await _repo.getMatchedStories(queryParameters: queryParameters);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            MatchStoryRes.fromJson(Map<String, dynamic>.from(res.data));
        final myStories = parsed.data?.items ?? [];

        _set(state.copyWith(
          matchedStoryRes: parsed,
          matchedStory: myStories,
        ));
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'getMatchedStories',
        errorCode: 'Story Fetch Error',
      );
      // _toast('Operation failed, please try again.');
    } finally {
      _set(state.copyWith(isFetchingMatched: false));
    }
  }

  // ───────────────────────── VIEWERS ─────────────────────────
  Future<void> getViewers({required String storyId}) async {
    _set(state.copyWith(isFetchingViewers: true));
    try {
      final res = await _repo.getViewers(storyId: storyId);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        _set(state.copyWith(responseModel: parsed));
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'getViewers',
        errorCode: 'Viewers Fetch Error',
      );
      _toast('Could not fetch viewers.');
    } finally {
      _set(state.copyWith(isFetchingViewers: false));
    }
  }

  // ───────────────────────── VIEW STORY ─────────────────────────
  Future<void> viewStory({
    required String storyId,
    required String userId,
  }) async {
    _set(state.copyWith(isViewing: true));
    try {
      final body = {'userId': userId};
      final res = await _repo.viewStory(storyId: storyId, body: body);
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ResponseModel.fromJson(Map<String, dynamic>.from(res.data));
        _set(state.copyWith(responseModel: parsed));
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'viewStory',
        errorCode: 'Story View Error',
      );
      _toast('Could not view story.');
    } finally {
      _set(state.copyWith(isViewing: false));
    }
  }

  // ───────────────────────── MY STORIES ─────────────────────────
  Future<void> getMyStory() async {
    _set(state.copyWith(isFetchingMine: true));
    try {
      final res = await _repo.me();
      if (res.isSuccessful && res.data != null) {
        final parsed = MyStoryRes.fromJson(Map<String, dynamic>.from(res.data));
        final myStories = parsed.data?.items ?? [];
        _set(state.copyWith(
          storyRes: parsed,
          myStories: myStories,
          stories: myStories,
        ));
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'meStories',
        errorCode: 'My Stories Error',
      );
    } finally {
      _set(state.copyWith(isFetchingMine: false));
    }
  }
}
