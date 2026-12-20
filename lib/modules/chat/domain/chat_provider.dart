// gen_chat_notifier.dart (fixed for Appwrite Realtime + Matches sync)
import 'dart:async';

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/chat/domain/states/chat_state.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';
import 'package:swipe/modules/matches/models/conversation_res.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
import 'package:swipe/modules/realtime/notifiers/realtime_controller.dart';

final genChatProvider =
    StateNotifierProvider<GenChatNotifier, GenChatState>((ref) {
  return GenChatNotifier(ref);
});

class GenChatNotifier extends StateNotifier<GenChatState> {
  GenChatNotifier(this.ref) : super(GenChatState()) {
    reload();
    _subscribeRealtime();
  }

  final Ref ref;

  StreamSubscription? _realtimeSub;

  // ------------------------------------------------------
  // 🟢 LOAD & MERGE CONVERSATIONS
  // ------------------------------------------------------

  Future<void> reload() => _loadChats();

  Future<void> _loadChats() async {
    try {
      state = state.copyWith(isLoading: true);

      final currentUserId = HiveStorage.userId?.toString();
      if (currentUserId == null ||
          currentUserId.isEmpty ||
          currentUserId == 'null') {
        state = state.copyWith(isLoading: false);
        return;
      }

      // (1) Appwrite conversations
      final List<Conversation> appwriteConvs =
          await AppWriteServices.getUserConversations(currentUserId);

      // (2) API conversations (matches backend)
      await ref
          .read(matchesViewModelProvider.notifier)
          .getConversations(userId: currentUserId);

      final matchesState = ref.read(matchesViewModelProvider);
      final List<ConversationItem> apiItems =
          matchesState.conversationsResponse?.data?.items ??
              const <ConversationItem>[];

      // (3) Merge Appwrite + API
      final Map<String, Conversation> merged = {};
      final Map<String, ConversationItem> apiById = {
        for (final it in apiItems)
          if ((it.conversationId ?? '').isNotEmpty) it.conversationId!: it
      };

      for (final conv in appwriteConvs) {
        final api = apiById[conv.id];
        if (api != null) {
          merged[conv.id] = conv.copyWith(
            lastMessageAt: api.lastMessageAt ?? conv.lastMessageAt,
            lastMessagePreview:
                api.lastMessagePreview ?? conv.lastMessagePreview,
          );
        } else {
          merged[conv.id] = conv;
        }
      }

      // Add API-only placeholders
      for (final api in apiItems) {
        final id = api.conversationId ?? '';
        if (!merged.containsKey(id) && id.isNotEmpty) {
          merged[id] = _conversationFromApiItem(api, currentUserId);
        }
      }

      // Sort newest first
      final sorted = merged.values.toList()
        ..sort((a, b) => (b.lastMessageAt).compareTo(a.lastMessageAt));

      final expected =
          matchesState.conversationsResponse?.data?.pageInfo?.count ??
              apiItems.length;

      state = state.copyWith(
        conversations: sorted,
        expectedCount: expected,
        isLoading: false,
      );

      _checkMatchCount();
    } catch (e, st) {
      LoggerService.logError(
        error: e,
        stackTrace: st,
        reason: '_loadChats merge',
        errorCode: 'GenChatMerge',
      );
      state = state.copyWith(isLoading: false);
    }
  }

  // ------------------------------------------------------
  // 🔵 REALTIME LISTENERS (Appwrite)
  // ------------------------------------------------------

  void _subscribeRealtime() {
    try {
      _realtimeSub = AppWriteRealtimeController.subscribeToRealtime()
          .listen((event) async {
        final payload = event.payload;
        if (payload.isEmpty) return;

        // Determine if it's a conversation or message event
        final bool isConvo = event.channels
            .any((c) => c.contains(ApiConstants.conversationCollectionId));
        final bool isMsg = event.channels
            .any((c) => c.contains(ApiConstants.messageCollectionId));

        if (isConvo && payload.containsKey('\$id')) {
          final convo = Conversation.fromJson(payload);
          log.d('Realtime conversation event: ${event.events}');
          _upsertConversation(convo);
        } else if (isMsg) {
          final msg = Message.fromJson(payload);
          log.d(
              'Realtime message event: ${event.events} for convo ${msg.conversationId}');
          await _handleIncomingMessage(msg);
        }
      });
    } catch (e, st) {
      LoggerService.logError(
        error: e,
        stackTrace: st,
        reason: 'RealtimeSubscribe',
        errorCode: 'RealtimeError',
      );
    }
  }

  Future<void> _handleIncomingMessage(Message msg) async {
    try {
      final List<Conversation> current = [...(state.conversations ?? [])];

      final idx = current.indexWhere((c) => c.id == msg.conversationId);

      if (idx >= 0) {
        final convo = current[idx].copyWith(
          lastMessageAt: msg.createdDateTime.millisecondsSinceEpoch,
          lastMessagePreview: msg.text,
        );
        current[idx] = convo;
        state = state.copyWith(conversations: current.cast<Conversation>());
      } else {
        // maybe new conversation — ensure proper typing
        final convs = await AppWriteServices.getUserConversations(
          HiveStorage.userId ?? '',
        );

        state = state.copyWith(conversations: convs);
      }
    } catch (e, st) {
      LoggerService.logError(
        error: e,
        stackTrace: st,
        reason: '_handleIncomingMessage',
        errorCode: 'RealtimeMessageHandler',
      );
    }
  }

  void _upsertConversation(Conversation convo) {
    final List<Conversation> convs = [...(state.conversations ?? [])];
    final idx = convs.indexWhere((c) => c.id == convo.id);

    if (idx >= 0) {
      convs[idx] = convo;
    } else {
      convs.add(convo);
    }

    convs.sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt));
    state = state.copyWith(conversations: convs);
  }

  @override
  void dispose() {
    _realtimeSub?.cancel();
    super.dispose();
  }

  // ------------------------------------------------------
  // 🟣 MATCH SYNC HELPERS
  // ------------------------------------------------------

  void _checkMatchCount() {
    Future.microtask(() {
      final count = state.conversations?.length ?? 0;
      if (count < (state.expectedCount ?? 0)) {
        _runCountCheck();
      }
    });
  }

  Future<void> _runCountCheck() async {
    try {
      final currentUserId = HiveStorage.userId?.toString() ?? '';
      if (currentUserId.isEmpty || currentUserId == 'null') return;

      final existing = state.conversations ?? [];
      final existingOthers = existing
          .map((c) => _otherUserId(c.userIds, currentUserId))
          .whereType<String>()
          .toSet();

      final matchesVM = ref.read(matchesViewModelProvider);
      final dynamic apiItems =
          matchesVM.conversationsResponse?.data?.items ?? [];

      final desiredOthers = <String>{};
      for (final item in apiItems) {
        final ids =
            ((item.userIds ?? []) as List).map((e) => e.toString()).toList();
        final other = _otherUserId(ids, currentUserId);
        if (other != null && other.isNotEmpty) desiredOthers.add(other);
      }

      final missing = desiredOthers.difference(existingOthers);
      for (final otherId in missing) {
        await AppWriteServices.createOrGetConversation(
          userIds: [currentUserId, otherId],
          senderId: currentUserId,
          firstMessageText: 'Match Found',
        );
      }

      await _loadChats();
    } catch (e, st) {
      LoggerService.logError(
        error: e,
        stackTrace: st,
        reason: 'runCountCheck',
        errorCode: 'MatchCountCheck',
      );
    }
  }

  // ------------------------------------------------------
  // 🔧 UTILITIES
  // ------------------------------------------------------

  Conversation _conversationFromApiItem(ConversationItem api, String me) {
    final ids =
        (api.userIds ?? const <String>[]).map((e) => e.toString()).toList();
    final senderInfo =
        (api.sender?.isNotEmpty ?? false) ? api.sender!.last : null;

    final senderId = senderInfo?.id ?? me;
    final senderName = senderInfo?.name;
    final senderImage = senderInfo?.profileImg;

    final createdAt = api.createdAt ?? 0;
    final lastAt = api.lastMessageAt ?? 0;

    return Conversation(
      id: api.conversationId ?? '',
      userIds: ids,
      senderId: senderId,
      senderName: senderName,
      senderImage: senderImage,
      lastMessagePreview: api.lastMessagePreview ?? '',
      createdAt: createdAt,
      lastMessageAt: lastAt,
      createdDateTime:
          DateTime.fromMillisecondsSinceEpoch(_normalizeToMs(createdAt)),
      updatedDateTime:
          DateTime.fromMillisecondsSinceEpoch(_normalizeToMs(lastAt)),
    );
  }

  int _normalizeToMs(int? t) => (t == null || t == 0)
      ? DateTime.now().millisecondsSinceEpoch
      : (t < 1e12 ? t * 1000 : t);

  String? _otherUserId(List<String> ids, String me) =>
      ids.firstWhere((u) => u != me, orElse: () => '');

  // external state sync
  void updateState(GenChatState data) {
    state = state.copyWith(
      expectedCount: data.expectedCount ?? state.expectedCount,
      isLoading: data.isLoading ?? state.isLoading,
      conversations: data.conversations ?? state.conversations,
    );
  }

  List<String> getMyChatUsers() {
    final me = HiveStorage.userId?.toString() ?? '';
    final convs = state.conversations ?? [];
    return convs
        .map((c) => _otherUserId(c.userIds, me))
        .whereType<String>()
        .toList();
  }
}
