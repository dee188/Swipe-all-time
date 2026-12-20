import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/modules/profile/views/wellbeing/models/review_model.dart';

class ReviewsState {
  // Loaders
  final bool isFetching;
  final bool isSaving;
  final bool isUpdating;

  // Data
  // final List<Review>? reviews;
  final ReviewModelRes? review;
  final ResponseModel? responseModel;

  // Error
  final String? errorMessage;

  const ReviewsState({
    this.isFetching = false,
    this.isSaving = false,
    this.isUpdating = false,
    // this.reviews,
    this.review,
    this.responseModel,
    this.errorMessage,
  });

  ReviewsState copyWith({
    bool? isFetching,
    bool? isSaving,
    bool? isUpdating,
    // List<Review>? reviews,
    ReviewModelRes? review,
    ResponseModel? responseModel,
    String? errorMessage,
  }) {
    return ReviewsState(
      isFetching: isFetching ?? this.isFetching,
      isSaving: isSaving ?? this.isSaving,
      isUpdating: isUpdating ?? this.isUpdating,
      // reviews: reviews ?? this.reviews,
      review: review ?? this.review,
      responseModel: responseModel ?? this.responseModel,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
