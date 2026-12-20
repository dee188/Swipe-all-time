import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/modules/home/data/model/home_feed_model.dart';

class HomeFeedState {
  final bool isLiking;
  final bool isLoadingHomeFeed;
  final int currentIndex;
  final String? errorMessage;
  final HomeFeedModel? homeFeedModel;
  final ResponseModel? actionResponse; // for like/send
  final List<HomeFeedProfileInfo>? myMatches;

  HomeFeedState({
    this.isLiking = false,
    this.isLoadingHomeFeed = false,
    this.myMatches,
    this.errorMessage,
    this.homeFeedModel,
    this.actionResponse,
    this.currentIndex = 0,
  });

  HomeFeedState copyWith({
    bool? isLiking,
    bool? isLoadingHomeFeed,
    int? currentIndex,
    String? errorMessage,
    HomeFeedModel? homeFeedModel,
    ResponseModel? actionResponse,
    List<HomeFeedProfileInfo>? myMatches,
  }) {
    return HomeFeedState(
      isLiking: isLiking ?? this.isLiking,
      isLoadingHomeFeed: isLoadingHomeFeed ?? this.isLoadingHomeFeed,
      myMatches: myMatches ?? this.myMatches,
      homeFeedModel: homeFeedModel ?? this.homeFeedModel,
      actionResponse: actionResponse ?? this.actionResponse,
      errorMessage: errorMessage ?? this.errorMessage,
      currentIndex: currentIndex ?? this.currentIndex,
    );
  }
}
