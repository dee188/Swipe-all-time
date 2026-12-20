import 'package:get/get.dart' as getx;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/app_analytics.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/chat/domain/chat_provider.dart';
import 'package:swipe/modules/chat/domain/states/chat_state.dart';
import 'package:swipe/modules/matches/data/impl/match_impl.dart';
import 'package:swipe/modules/matches/data/state/match_state.dart';
import 'package:swipe/modules/matches/models/conversation_res.dart';
import 'package:swipe/modules/matches/models/match_response.dart';
import 'package:swipe/modules/matches/models/messages_res.dart';

/// Primary VM used across the app
final matchesViewModelProvider =
    NotifierProvider<MatchesViewModel, MatchesViewState>(
  MatchesViewModel.new,
);

class MatchesViewModel extends Notifier<MatchesViewState> {
  @override
  MatchesViewState build() => const MatchesViewState();

  MatchesRepositoryImpl get _repo => ref.read(matchesRepoProvider);

  // UI helpers
  void _setLoaders(MatchesViewState newState) => state = newState;

  void _showToast(String msg) {
    ToastNotification.showSimpleNotification(title: msg);
  }

  void _logEvent(String name) {
    AppAnalytics.logEvent(name: name, parameters: {'status': 'success'});
  }

  void goBack() => getx.Get.back();

  // ────────────────── Actions ──────────────────

  Future<void> getMatches() async {
    _setLoaders(state.copyWith(isFetchingMatches: true));
    try {
      final res = await _repo.getMatches(
        queryParameters: {
          "userId": HiveStorage.userId,
        },
      );

      if (res.isSuccessful && res.data is Map<String, dynamic>) {
        final parsed = MatchResponseModel.fromJson(
          Map<String, dynamic>.from(res.data),
        );
        log.d('This is item res: ${parsed.data?.items?.length}');
        _logEvent('getMatches');
        _setLoaders(state.copyWith(matchesResponse: parsed));

        final List<MatchInfo>? list = parsed.data?.items;
        if ((list?.isNotEmpty ?? false)) {
          _populateChat(matchesCount: list!.length);
        }
      } else {
        log.d(res.message ?? 'Failed to fetch matches.');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'getMatches',
        errorCode: 'Fetch Matches Error',
      );
      _showToast('Operation failed, try again.');
    } finally {
      _setLoaders(state.copyWith(isFetchingMatches: false));
    }
  }

  Future<void> getConversations({required String userId}) async {
    _setLoaders(state.copyWith(isFetchingConversations: true));
    try {
      final res = await _repo.getConversations(queryParameters: {
        "userId": userId,
        "includeProfiles": true,
      });

      if (res.isSuccessful) {
        _logEvent('getConversations');
        final parsed =
            ConversationModel.fromJson(Map<String, dynamic>.from(res.data));
        final items = parsed.data?.items ?? [];
        _setLoaders(state.copyWith(
          conversationsResponse: parsed,
          conversationItem: items,
        ));
        // optional: sync expected count for your genChatProvider
        if (items.isNotEmpty) {
          await _populateChat(matchesCount: items.length);
        }
      } else {
        log.d(res.message ?? 'Failed to fetch conversations.');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'getConversations',
        errorCode: 'Fetch Conversations Error',
      );
      _showToast('Operation failed, try again.');
    } finally {
      _setLoaders(state.copyWith(isFetchingConversations: false));
    }
  }

  Future<void> fetchMessages({
    required String userId,
    required String conversationId,
  }) async {
    _setLoaders(state.copyWith(isFetchingMessages: true));
    try {
      final res = await _repo.fetchMessages(
        queryParameters: {
          "userId": userId,
          "conversationId": conversationId,
        },
      );

      if (res.isSuccessful) {
        _logEvent('fetchMessages');
        final parsed = MessagesModel.fromJson(
          Map<String, dynamic>.from(res.data),
        );
        _setLoaders(state.copyWith(messagesResponse: parsed));
      } else {
        log.d(res.message ?? 'Failed to fetch messages.');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'fetchMessages',
        errorCode: 'Fetch Messages Error',
      );
      _showToast('Operation failed, try again.');
    } finally {
      _setLoaders(state.copyWith(isFetchingMessages: false));
    }
  }

  Future<void> reportUser({
    required String reportedId,
    required String matchId,
    required String reason,
    String? details,
  }) async {
    _setLoaders(state.copyWith(isReportingUser: true));
    try {
      final body = {
        "reporterId": HiveStorage.userId,
        "reportedId": reportedId,
        "matchId": matchId,
        "reason": reason,
        if (details != null) "details": details,
      };

      final res = await _repo.reportUser(body: body);

      if (res.isSuccessful) {
        _logEvent('reportUser');
        _showToast(res.message ?? 'Report submitted successfully.');
      } else {
        _showToast(res.message ?? "Failed to submit report.");
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'reportUser',
        errorCode: 'Report User Error',
      );
      _showToast('Operation failed, try again.');
    } finally {
      _setLoaders(state.copyWith(isReportingUser: false));
    }
  }

  Future<void> sendMessage({
    required String conversationId,
    required String text,
    List<String>? attachments, // optional
  }) async {
    _setLoaders(state.copyWith(isSendingMessage: true));
    try {
      final body = {
        "conversationId": conversationId,
        "senderId": HiveStorage.userId,
        "text": text,
        if (attachments != null) "attachments": attachments,
      };

      final res = await _repo.sendMessage(body: body);

      if (res.isSuccessful) {
        _logEvent('sendMessage');
        _showToast(res.message ?? 'Message sent');
        // Optionally refetch messages
        await fetchMessages(
          userId: HiveStorage.userId.toString(),
          conversationId: conversationId,
        );
      } else {
        log.d(res.message ?? 'Failed to send message.');
      }
    } catch (e, s) {
      LoggerService.logError(
        error: e,
        stackTrace: s,
        reason: 'sendMessage',
        errorCode: 'Send Message Error',
      );
      _showToast('Operation failed, try again.');
    } finally {
      _setLoaders(state.copyWith(isSendingMessage: false));
    }
  }

  bool checkUser({String? userId}) {
    final list = state.matchesResponse?.data?.items;
    if (list == null) return false;
    return list.any((m) => m.userDetail?.id == userId);
  }

  Future<void> _populateChat({required int matchesCount}) async {
    ref.read(genChatProvider.notifier).updateState(
          GenChatState(
            expectedCount: matchesCount,
          ),
        );
  }
}
