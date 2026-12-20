import 'package:swipe/cores/services/api_response.dart';

/// Contract for review management.
abstract class ReviewsRepository {
  // ───────────────────────── REVIEWS ─────────────────────────

  /// Save/create a new review.
  Future<ApiResponse> saveReview({
    required Map<String, dynamic> body,
  });

  /// Fetch list of reviews.
  Future<ApiResponse> fetchReviews({
    required Map<String, dynamic> queryParameters,
  });

  /// Update an existing review.
  Future<ApiResponse> updateReview({
    required String reviewId,
    required Map<String, dynamic> body,
  });
}
