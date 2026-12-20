import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/modules/profile/model/basic_info_model.dart';
import 'package:swipe/modules/profile/model/chat_insight_model.dart';
import 'package:swipe/modules/profile/model/match_insight_model.dart';

class InsightViewState {
  final bool isFetchingProfileStats;
  final bool isFetchingChatStats;
  final bool isFetchingMatchStats;
  final String? errorMessage;

  final ResponseModel? responseModel;
  final BasicInfoModel? profileStats;
  final ChatInsightModel? chatStats;
  final MatchInsightModel? matchStats;

  const InsightViewState({
    this.isFetchingProfileStats = false,
    this.isFetchingChatStats = false,
    this.isFetchingMatchStats = false,
    this.errorMessage,
    this.responseModel,
    this.profileStats,
    this.chatStats,
    this.matchStats,
  });

  InsightViewState copyWith({
    bool? isFetchingProfileStats,
    bool? isFetchingChatStats,
    bool? isFetchingMatchStats,
    String? errorMessage,
    ResponseModel? responseModel,
    BasicInfoModel? profileStats,
    ChatInsightModel? chatStats,
    MatchInsightModel? matchStats,
  }) {
    return InsightViewState(
      isFetchingProfileStats:
          isFetchingProfileStats ?? this.isFetchingProfileStats,
      isFetchingChatStats: isFetchingChatStats ?? this.isFetchingChatStats,
      isFetchingMatchStats: isFetchingMatchStats ?? this.isFetchingMatchStats,
      errorMessage: errorMessage ?? this.errorMessage,
      responseModel: responseModel ?? this.responseModel,
      profileStats: profileStats ?? this.profileStats,
      chatStats: chatStats ?? this.chatStats,
      matchStats: matchStats ?? this.matchStats,
    );
  }
}
