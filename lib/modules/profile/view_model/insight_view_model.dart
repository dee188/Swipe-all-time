import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/profile/data/impl/insight_repo_impl.dart';
import 'package:swipe/modules/profile/data/state/insight_state.dart';
import 'package:swipe/modules/profile/model/basic_info_model.dart';
import 'package:swipe/modules/profile/model/chat_insight_model.dart';
import 'package:swipe/modules/profile/model/match_insight_model.dart';

/// Provider
final insightViewModelProvider =
    NotifierProvider<InsightViewModel, InsightViewState>(InsightViewModel.new);

/// View-model
class InsightViewModel extends Notifier<InsightViewState> {
  @override
  InsightViewState build() {
    return InsightViewState();
  }

  InsightRepositoryImpl get _repo => ref.read(insightRepoProvider);

  void _setLoaders(InsightViewState newState) => state = newState;

  /// ----------------------------------------------------------------------------
  /// API Calls
  /// ----------------------------------------------------------------------------
  Future<void> fetchProfileStats() async {
    _setLoaders(state.copyWith(isFetchingProfileStats: true));
    try {
      final res = await _repo.fetchProfileStats(
        userId: HiveStorage.userId.toString(),
      );
      if (res.isSuccessful && res.data != null) {
        final parsed =
            BasicInfoModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(profileStats: parsed);
        HiveStorage.fullName = parsed.data?.name ?? '';
        HiveStorage.userDob = parsed.data?.dateOfBirth.toString() ?? '';
      } else {
        log.d(res.message ?? 'Unable to fetch profile stats');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchProfileStats',
      );
      log.d('Failed to fetch profile stats');
    } finally {
      _setLoaders(state.copyWith(isFetchingProfileStats: false));
    }
  }

  Future<void> fetchOtherProfileStats({required String userId}) async {
    _setLoaders(state.copyWith(isFetchingProfileStats: true));
    try {
      final res = await _repo.fetchProfileStats(
        userId: userId,
      );
      if (res.isSuccessful && res.data != null) {
        final parsed =
            BasicInfoModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(profileStats: parsed);
      } else {
        log.d(res.message ?? 'Unable to fetch profile stats');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchProfileStats',
      );
      log.d('Failed to fetch profile stats');
    } finally {
      _setLoaders(state.copyWith(isFetchingProfileStats: false));
    }
  }

  Future<void> fetchChatStats() async {
    _setLoaders(state.copyWith(isFetchingChatStats: true));
    try {
      final res = await _repo.fetchChatStats(
        userId: HiveStorage.userId.toString(),
      );
      if (res.isSuccessful && res.data != null) {
        final parsed =
            ChatInsightModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(chatStats: parsed);
      } else {
        log.d(res.message ?? 'Unable to fetch chat stats');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchChatStats',
      );
      log.d('Failed to fetch chat stats');
    } finally {
      _setLoaders(state.copyWith(isFetchingChatStats: false));
    }
  }

  Future<void> fetchMatchStats() async {
    _setLoaders(state.copyWith(isFetchingMatchStats: true));
    try {
      final res = await _repo.fetchMatchStats(
        userId: HiveStorage.userId.toString(),
      );
      if (res.isSuccessful && res.data != null) {
        final parsed =
            MatchInsightModel.fromJson(Map<String, dynamic>.from(res.data));
        state = state.copyWith(matchStats: parsed);
      } else {
        log.d(res.message ?? 'Unable to fetch match stats');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchMatchStats',
      );
      log.d('Failed to fetch match stats');
    } finally {
      _setLoaders(state.copyWith(isFetchingMatchStats: false));
    }
  }
}
