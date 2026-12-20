import 'package:get/get.dart' as getx;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/app_analytics.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/profile/views/wellbeing/data/impl/review_impl.dart';
import 'package:swipe/modules/profile/views/wellbeing/domain/state/review_state.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/review_model.dart';

final reviewsViewModelProvider =
    NotifierProvider<ReviewsViewModel, ReviewsState>(
  ReviewsViewModel.new,
);

class ReviewsViewModel extends Notifier<ReviewsState> {
  ReviewsRepositoryImpl get _repo => ref.read(reviewsRepoProvider);

  @override
  ReviewsState build() => const ReviewsState();

  void _set(ReviewsState s) => state = s;
  void _log(String name) =>
      AppAnalytics.logEvent(name: name, parameters: {'status': 'success'});
  void _toast(String message) =>
      ToastNotification.showSimpleNotification(title: message);

  // ——————————————————— REVIEWS ———————————————————

  Future<void> fetchReviews({
    required String therapistId,
  }) async {
    _set(state.copyWith(isFetching: true));
    try {
      final queryParameters = {
        'therapistId': therapistId,
      };
      final res = await _repo.fetchReviews(queryParameters: queryParameters);
      if (res.isSuccessful) {
        final parsed =
            ReviewModelRes.fromJson(Map<String, dynamic>.from(res.data));

        // final parsed = (res.data['data'] as List)
        //     .map((e) => Review.fromJson(Map<String, dynamic>.from(e)))
        //     .toList();
        state = state.copyWith(review: parsed);
        _log('reviews_fetch');
      } else {
        _toast(res.message ?? 'Failed to fetch reviews');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'fetchReviews',
          errorCode: 'Fetch Reviews Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isFetching: false));
    }
  }

  Future<void> saveReview(Map<String, dynamic> body) async {
    _set(state.copyWith(isSaving: true));
    try {
      final res = await _repo.saveReview(body: body);
      if (res.isSuccessful && res.data != null) {
        // final parsed = Review.fromJson(Map<String, dynamic>.from(res.data));
        // state = state.copyWith(review: parsed);
        _log('review_save');
        _toast(res.message ?? 'Review saved');
        getx.Get.offAllNamed(Routes.dashboardScreen);
      } else {
        _toast(res.message ?? 'Failed to save review');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'saveReview',
          errorCode: 'Save Review Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isSaving: false));
    }
  }

  Future<void> updateReview({
    required String reviewId,
    required Map<String, dynamic> body,
  }) async {
    _set(state.copyWith(isUpdating: true));
    try {
      final res = await _repo.updateReview(reviewId: reviewId, body: body);
      if (res.isSuccessful && res.data != null) {
        // final parsed = Review.fromJson(Map<String, dynamic>.from(res.data));
        // state = state.copyWith(review: parsed);
        _log('review_update');
        _toast(res.message ?? 'Review updated');
      } else {
        _toast(res.message ?? 'Failed to update review');
      }
    } catch (e, s) {
      LoggerService.logError(
          error: e,
          stackTrace: s,
          reason: 'updateReview',
          errorCode: 'Update Review Error');
      _toast('Operation failed, try again.');
    } finally {
      _set(state.copyWith(isUpdating: false));
    }
  }
}
