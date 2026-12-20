import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/cores/services/api_response.dart';
import 'package:swipe/cores/services/api_service.dart';
import 'package:swipe/modules/profile/views/wellbeing/data/repo/review_repo.dart';

final reviewsRepoProvider = Provider<ReviewsRepositoryImpl>((ref) {
  return ReviewsRepositoryImpl(apiService: ref.read(apiServiceProvider));
});

class ReviewsRepositoryImpl implements ReviewsRepository {
  final ApiService apiService;
  const ReviewsRepositoryImpl({required this.apiService});

  // ——————————————————— REVIEWS ———————————————————

  @override
  Future<ApiResponse> fetchReviews({
    required Map<String, dynamic> queryParameters,
  }) {
    return apiService.getData(
      Endpoints.reviewsEndpoint,
      hasHeader: true,
      queryParameters: queryParameters,
    );
  }

  @override
  Future<ApiResponse> saveReview({
    required Map<String, dynamic> body,
  }) {
    return apiService.postData(
      Endpoints.reviewsEndpoint,
      hasHeader: true,
      body: body,
    );
  }

  @override
  Future<ApiResponse> updateReview({
    required String reviewId,
    required Map<String, dynamic> body,
  }) {
    return apiService.patchData(
      '${Endpoints.reviewsEndpoint}/$reviewId',
      hasHeader: true,
      body: body,
    );
  }
}
