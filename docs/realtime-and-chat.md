# Realtime, Chat & Calls Deep Dive

## 1. Appwrite Realtime (`lib/modules/realtime/notifiers/realtime_controller.dart`)

Global realtime events are managed by `AppWriteRealtimeController` and exposed via two Riverpod providers:
- `realtimeConnectionProvider` (`StateProvider<bool>`) — Current WebSocket connection state.
- `realtimeLoadingProvider` (`StateProvider<bool>`) — Controls the global `BotToast` loading overlay in `lib/swipe.dart`.

### Lifecycle & Authentication
1. `AppWriteRealtimeController.init(ref)` is called from `SwipeWrapper` on mount and whenever `appWriteNotifierProvider` transitions to an authenticated session (`next.session != null` in `lib/swipe.dart`).
2. `_authenticateClient()` checks `HiveStorage.accessToken` and sets `AppWriteServices.client.setJWT(jwt)`, falling back to `AppWriteServices.account.get()` if no stored JWT is present.
3. `_connect()` verifies `HiveStorage.userId` is present and calls `subscribeToRealtime()`.
4. On logout (`next.session == null`), `AppWriteRealtimeController.unsubscribe()` closes the `RealtimeSubscription` and resets `_connected` and `realtimeConnectionProvider`.

### Subscribed Channels
`AppWriteServices.realtime.subscribe([...])` listens to document events across `ApiConstants.swipeDB`:
- `conversationCollectionId` → `_handleConversation` → updates `conversationsProvider`
- `messageCollectionId` → `_handleMessage` → updates `messagesProvider`, caches to Hive via `HiveStorage.addOrUpdateMessage(...)`, and live-updates `chatRoomProvider` if `chatState.roomId == model.conversationId` (plus `scrollToBottom()`)
- `matchCollectionId` → `_handleMatch` → updates `matchesProvider`
- `swipeCollectionId` → `_handleSwipe` → updates `swipesProvider`
- `storiesCollectionId` → `_handleStory` → updates `storiesProvider`
- `storyViewersCollectionId` → `_handleStoryViewer` → updates `storyViewersProvider`
- `presencesCollectionId` → `_handlePresence` → updates `presenceProvider`
- `users.<userId>` → logs user-channel events

### Reconnection Strategy
On stream error or closure, `_onDisconnected()` triggers `_attemptReconnect()` with exponential backoff:
`Duration(seconds: (1 << _retryCount).clamp(1, 30))` (1s, 2s, 4s, ... capped at 30s), resetting `_retryCount` to `0` once `_onConnected()` fires.

---

## 2. Audio & Video Calls (`lib/modules/chat/domain/audio_call_provider.dart`)

Voice/video calling is managed by `AgoraNotifier` (`agoraProvider = StateNotifierProvider<AgoraNotifier, AgoraState>`):
- Wraps `agora_rtc_engine` (`RtcEngine`, `RtcEngineEventHandler`) using `ChannelProfileType.channelProfileLiveBroadcasting`.
- Uses `ApiConstants.agoraAppId`, `ApiConstants.agoraChannel`, and `ApiConstants.agoraToken`.
- Manages ringing feedback via `just_audio` (`AudioPlayer` playing `assets/sound/calling_sound.mp3` at `0.8` volume in `LoopMode.all`).
- Tracks call metadata via `CallInfo` (`updateCallInfo`) and receiver-join timeouts (`_waitForReceiverTimer`).

---

## 3. Therapist Chat (`lib/modules/profile/views/wellbeing/presentation/others/therapist_chat_page.dart`)

The wellbeing therapist chat uses `agora_chat_sdk`:
- Initializes `ChatClient.getInstance.init(ChatOptions.withAppKey(ApiConstants.agoraAppId, autoLogin: false))` and `ChatClient.getInstance.startCallback()` once per session (`_sdkInitialized`).
- Authenticates the user with `ChatClient.getInstance` via `_ensureLoggedIn(token, ref)`.
