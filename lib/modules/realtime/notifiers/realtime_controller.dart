import 'dart:async';

import 'package:appwrite/appwrite.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';
import 'package:swipe/modules/realtime/models/match_model.dart';
import 'package:swipe/modules/realtime/models/presence_model.dart';
import 'package:swipe/modules/realtime/models/story_model.dart';
import 'package:swipe/modules/realtime/models/story_views_model.dart';
import 'package:swipe/modules/realtime/models/swipe_model.dart';
import 'package:swipe/modules/realtime/notifiers/all_realtime_notifers.dart';

/// Riverpod provider to expose connection status
final realtimeConnectionProvider = StateProvider<bool>((_) => false);

/// Riverpod provider to expose loading status
final realtimeLoadingProvider = StateProvider<bool>((_) => false);

class AppWriteRealtimeController {
  static late WidgetRef _ref;
  static RealtimeSubscription? _subscription;
  static bool _connected = false;
  static bool _isReconnecting = false;
  static int _retryCount = 0;
  static Timer? _reconnectTimer;

  // No longer needed: static final Client _client = ...
  // No longer needed: static final Account _account = ...
  // No longer needed: static final Realtime _realtime = ...

  /// Initialize and connect
  static Future<void> init(WidgetRef ref) async {
    if (_connected) return;
    _ref = ref;

    // Delay state update to avoid "Tried to modify a provider while the widget tree was building"
    Future.microtask(() {
      _ref.read(realtimeLoadingProvider.notifier).state = true;
    });

    try {
      await _authenticateClient();
      await _connect();
    } finally {
      Future.microtask(() {
        _ref.read(realtimeLoadingProvider.notifier).state = false;
      });
    }
  }

  /// Authenticate client using stored JWT or session
  static Future<void> _authenticateClient() async {
    try {
      final jwt = HiveStorage.accessToken;
      if (jwt.isNotEmpty && jwt != 'null') {
        AppWriteServices.client.setJWT(jwt);
        // log.d('🔐 Using stored JWT for Appwrite Realtime.');
      } else {
        final user = await AppWriteServices.account.get();
        log.d('✅ Authenticated as ${user.$id}');
      }
    } catch (e) {
      log.e('⚠️ Auth error: $e');
    }
  }

  /// Connect and listen to realtime channels
  static Future<void> _connect() async {
    final uid = HiveStorage.userId ?? '';
    if (uid.isEmpty || uid == 'null') {
      log.d("⛔ Skipping Realtime: userId missing");
      return;
    }
    subscribeToRealtime();
  }

  static StreamController<RealtimeMessage>? _streamController;

  static Stream<RealtimeMessage> subscribeToRealtime() {
    _streamController ??= StreamController<RealtimeMessage>.broadcast();

    if (_subscription == null) {
      log.d("🚀 Initializing global Realtime subscription...");
      _subscription = AppWriteServices.realtime.subscribe([
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.conversationCollectionId}.documents',
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.messageCollectionId}.documents',
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.matchCollectionId}.documents',
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.swipeCollectionId}.documents',
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.storiesCollectionId}.documents',
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.storyViewersCollectionId}.documents',
        'databases.${ApiConstants.swipeDB}.collections.${ApiConstants.presencesCollectionId}.documents',
        'users.${HiveStorage.userId}',
      ]);

      _subscription!.stream.listen((event) {
        try {
          if (!_connected) _onConnected();
          final payload = event.payload;
          final events = event.events;

          for (final e in events) {
            if (e.contains(ApiConstants.matchCollectionId)) {
              _handleMatch(payload);
            } else if (e.contains(ApiConstants.swipeCollectionId)) {
              _handleSwipe(payload);
            } else if (e.contains(ApiConstants.storiesCollectionId)) {
              _handleStory(payload);
            } else if (e.contains(ApiConstants.storyViewersCollectionId)) {
              _handleStoryViewer(payload);
            } else if (e.contains(ApiConstants.presencesCollectionId)) {
              _handlePresence(payload);
            } else if (e.contains(ApiConstants.messageCollectionId)) {
              _handleMessage(payload);
            } else if (e.contains(ApiConstants.conversationCollectionId)) {
              _handleConversation(payload);
            } else if (e.contains('users.${HiveStorage.userId}')) {
              log.d('👤 User channel event: $payload');
            } else if (e.contains('account')) {
              log.d('🧾 Account event: $payload');
            }
          }
          _streamController?.add(event);
        } catch (e) {
          log.e('⚠️ Realtime stream processing error: $e');
          _onDisconnected();
        }
      }, onError: (e) {
        log.e('⚠️ Realtime stream error: $e');
        _onDisconnected();
      }, onDone: () {
        log.d('🔌 Realtime stream closed.');
        _onDisconnected();
      });
    }

    return _streamController!.stream;
  }

  // ----------------------------
  // 🔄 Connection management
  // ----------------------------

  static void _onConnected() {
    _connected = true;
    _retryCount = 0;
    _isReconnecting = false;
    _reconnectTimer?.cancel();
    _ref.read(realtimeConnectionProvider.notifier).state = true;
    log.d("✅ Realtime connected!");
  }

  static void _onDisconnected() {
    if (!_connected) return;
    _connected = false;
    _ref.read(realtimeConnectionProvider.notifier).state = false;
    // log.d("🔌 Realtime disconnected");
    _attemptReconnect();
  }

  static void _attemptReconnect() {
    if (_isReconnecting) return;
    _isReconnecting = true;

    final delay = Duration(seconds: (1 << _retryCount).clamp(1, 30));
    log.d("🔁 Attempting reconnect in ${delay.inSeconds}s...");

    _reconnectTimer = Timer(delay, () async {
      _retryCount++;
      _isReconnecting = false;
      log.d("🔄 Reconnecting attempt #$_retryCount");
      // await _authenticateClient();
      await _connect();
    });
  }

  /// Manual unsubscribe
  static void unsubscribe() {
    _subscription?.close();
    _subscription = null;
    _connected = false;
    _ref.read(realtimeConnectionProvider.notifier).state = false;
    log.d('🔌 Realtime unsubscribed');
  }

  // ----------------------------
  // 🔧 Handlers
  // ----------------------------
  static void _handleMatch(Map<String, dynamic> json) {
    try {
      final model = MatchModel.fromJson(json);
      _ref.read(matchesProvider.notifier).addOrUpdate(model);
      log.d('✅ Match updated: ${model.id}');
    } catch (e) {
      log.e('❌ Match handler error: $e');
    }
  }

  static void _handleSwipe(Map<String, dynamic> json) {
    try {
      final model = SwipeModel.fromJson(json);
      _ref.read(swipesProvider.notifier).addOrUpdate(model);
      log.d('✅ Swipe updated: ${model.id}');
    } catch (e) {
      log.e('❌ Swipe handler error: $e');
    }
  }

  static void _handleStory(Map<String, dynamic> json) {
    try {
      final model = StoryModel.fromJson(json);
      _ref.read(storiesProvider.notifier).upsert(model);
      log.d('✅ Story updated: ${model.id}');
    } catch (e) {
      log.e('❌ Story handler error: $e');
    }
  }

  static void _handleStoryViewer(Map<String, dynamic> json) {
    try {
      final model = StoryViewerModel.fromJson(json);
      _ref.read(storyViewersProvider.notifier).addOrUpdate(model);
      log.d('✅ Story Viewer updated: ${model.id}');
    } catch (e) {
      log.e('❌ StoryViewer handler error: $e');
    }
  }

  static void _handlePresence(Map<String, dynamic> json) {
    try {
      final model = PresenceModel.fromJson(json);
      _ref.read(presenceProvider.notifier).updatePresence(model.userId, model);
      log.d('✅ Presence updated: ${model.userId}');
    } catch (e) {
      log.e('❌ Presence handler error: $e');
    }
  }

  static void _handleMessage(Map<String, dynamic> json) async {
    try {
      final model = Message.fromJson(json);

      // 1️⃣ Update in-memory message list
      _ref.read(messagesProvider.notifier).addOrUpdate(model);

      // 2️⃣ Save to Hive cache
      await HiveStorage.addOrUpdateMessage(model.conversationId, model);

      // 3️⃣ If this message belongs to the open chat room, update it live
      final chatState = _ref.read(chatRoomProvider);
      if (chatState.roomId == model.conversationId) {
        final currentMsgs = chatState.messages ?? [];
        final idx = currentMsgs.indexWhere((m) => m.id == model.id);
        if (idx >= 0) {
          currentMsgs[idx] = model;
        } else {
          currentMsgs.add(model);
        }
        _ref.read(chatRoomProvider.notifier).updateChatState({
          "messages": [...currentMsgs],
        });
      }
      _ref.read(chatRoomProvider.notifier).scrollToBottom();
      log.d('✅ Message updated: ${model.text} (${model.id})');
    } catch (e, st) {
      log.e('❌ Message handler error: $e\n$st');
    }
  }

  static void _handleConversation(Map<String, dynamic> json) {
    try {
      final model = Conversation.fromJson(json);
      _ref.read(conversationsProvider.notifier).addOrUpdate(model);
      log.d('✅ Conversation updated: ${model.id}');
    } catch (e) {
      log.e('❌ Conversation handler error: $e');
    }
  }
}
