import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/app_analytics.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/ui_handler_impl.dart';
import 'package:swipe/modules/home/data/impl/home_repo_impl.dart';
import 'package:swipe/modules/home/data/model/home_feed_model.dart';
import 'package:swipe/modules/home/data/state/home_state.dart';

final homeFeedProvider =
    NotifierProvider<HomeFeedViewModel, HomeFeedState>(HomeFeedViewModel.new);

class HomeFeedViewModel extends Notifier<HomeFeedState> {
  late final UIHandler uiHandler;

  @override
  HomeFeedState build() {
    uiHandler = ref.read(authenticationUIHandlerProvider);
    return HomeFeedState();
  }

  HomeRepositoryImpl get _repo => ref.read(homeRepoProvider);

  void _setLoaders(HomeFeedState newState) => state = newState;
  void _showToast(String msg) {
    ToastNotification.showSimpleNotification(title: msg);
  }

  void _logEvent(String name) {
    AppAnalytics.logEvent(name: name, parameters: {'status': 'success'});
  }

  void resetFeed() {
    fetchMyFeed();
  }

  void clearErrorMessage() {
    state = state.copyWith(errorMessage: null);
  }

  Future<void> fetchMyFeed() async {
    _setLoaders(state.copyWith(isLoadingHomeFeed: true));

    try {
      final queryParameter = {
        "userId": HiveStorage.userId.toString(),
      };

      final res = await _repo.fetchHomeFeed(queryParameter: queryParameter);

      if (res.isSuccessful && res.data != null) {
        // Parse raw response into HomeFeedModel
        final rawData = res.data as Map<String, dynamic>;
        final homeFeedModel = HomeFeedModel.fromJson(rawData);

        // Extract matches if available
        final matches = homeFeedModel.matches ?? [];

        // Update state with both the full model and individual matches
        state = state.copyWith(
          homeFeedModel: homeFeedModel,
          myMatches: matches,
        );
      } else {
        log.d(res.message ?? "Failed to fetch feed");
        // _setError(res.message ?? "Failed to fetch feed");
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchHomeFeed',
        errorCode: 'Fetch HomeFeed Error',
      );
    } finally {
      // Reset loader
      _setLoaders(state.copyWith(isLoadingHomeFeed: false));
    }
  }

  Future<void> likeUser({
    required String likedUserId,
    required String action,
    required String feature,
    required double matchPercentage,
  }) async {
    _setLoaders(state.copyWith(isLiking: true));
    try {
      final body = {
        "swiperUserId": HiveStorage.userId,
        "targetUserId": likedUserId,
        "action": action, //"Like", "Pass",
        "matchPercentage": matchPercentage, //90.1,
        "feature": feature, // "interests"
      };

      final res = await _repo.like(body: body);

      if (res.isSuccessful && res.data != null) {
        _logEvent('like');
        _showToast(res.message ?? 'Liked!');
        _setLoaders(state.copyWith(
          actionResponse:
              ResponseModel.fromJson(res.data as Map<String, dynamic>),
        ));
        resetFeed();
      } else {
        _showToast(res.message ?? 'Failed to like.');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'likeUser',
        errorCode: 'Like Error',
      );
      _showToast('Operation failed, try again.');
    } finally {
      _setLoaders(state.copyWith(isLiking: false));
    }
  }

  void handleSwipe(
    HomeFeedProfileInfo profileInfo,
    bool isLiked,
  ) {
    final updated = List<HomeFeedProfileInfo>.from(state.myMatches ?? []);
    updated.removeWhere(
      (p) => p.metadata?.userId == profileInfo.metadata?.userId,
    );
    state = state.copyWith(myMatches: updated);

    if (isLiked) {
      likeUser(
        likedUserId: profileInfo.metadata!.userId!,
        action: "Like",
        matchPercentage: profileInfo.score!,
        feature: "interest",
      );
    }
  }
}
