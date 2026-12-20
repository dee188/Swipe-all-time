// // web_socket_handler.dart
// import 'dart:async';
// import 'dart:convert';

// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:swipe/core/api_handler/constants.dart'; // ⬅️ for ApiConstants.* ids
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/cores/others/local_storage.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/chat/domain/repository/chat_provider.dart';
// import 'package:swipe/modules/chat/presentation/chat_main/riverpod/chat_room.dart';
// import 'package:swipe/modules/home/data/model/web_socket_box.dart';
// import 'package:swipe/modules/matches/view_model/match_view_model.dart';
// import 'package:web_socket_channel/status.dart' as status;
// import 'package:web_socket_channel/web_socket_channel.dart';

// /// ✅ Rename to avoid clash with Flutter's ConnectionState
// enum SocketConnectionState {
//   disconnected,
//   connecting,
//   connected,
//   reconnecting,
//   error,
// }

// /// Raw WebSocket message
// class RawMessage {
//   final String data;
//   final DateTime timestamp;

//   RawMessage(this.data) : timestamp = DateTime.now();
// }

// /// Appwrite WebSocket client with reconnection and parsing capabilities
// class AppwriteSocket {
//   // Core configuration
//   final String _webSocketUrl;
//   final Duration _pingInterval;
//   final int _maxReconnectAttempts;
//   final Duration _baseReconnectDelay;

//   // Internal state
//   WebSocketChannel? _channel;
//   SocketConnectionState _connectionState = SocketConnectionState.disconnected;
//   int _reconnectAttempts = 0;
//   Timer? _reconnectTimer;
//   Timer? _pingTimer;
//   DateTime? _lastMessageTime;

//   StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

//   // Stream controllers
//   final StreamController<RawMessage> _rawMessagesController =
//       StreamController<RawMessage>.broadcast();

//   final StreamController<SocketConnectionState> _connectionStateController =
//       StreamController<SocketConnectionState>.broadcast();

//   // Public streams
//   Stream<RawMessage> get onRawMessage => _rawMessagesController.stream;
//   Stream<SocketConnectionState> get onConnectionStateChange =>
//       _connectionStateController.stream;

//   // Public state access
//   SocketConnectionState get connectionState => _connectionState;
//   bool get isConnected => _connectionState == SocketConnectionState.connected;
//   WebSocketChannel? get debugChannel => _channel; // For debugging only

//   AppwriteSocket({
//     required String webSocketUrl,
//     Duration pingInterval = const Duration(seconds: 30),
//     int maxReconnectAttempts = 10,
//     Duration baseReconnectDelay = const Duration(seconds: 2),
//   })  : _webSocketUrl = webSocketUrl,
//         _pingInterval = pingInterval,
//         _maxReconnectAttempts = maxReconnectAttempts,
//         _baseReconnectDelay = baseReconnectDelay {
//     _setupConnectivityListener();
//   }

//   /// Connect to the WebSocket server
//   void connect() {
//     if (_connectionState == SocketConnectionState.connected ||
//         _connectionState == SocketConnectionState.connecting) {
//       return;
//     }

//     _setConnectionState(SocketConnectionState.connecting);
//     _initializeWebSocket();
//   }

//   /// Disconnect from the WebSocket server
//   void disconnect() {
//     _cleanupConnection();
//     _setConnectionState(SocketConnectionState.disconnected);
//   }

//   /// Force reconnection to the WebSocket server
//   void reconnect() {
//     _logEvent('Manual reconnection requested');
//     _cleanupConnection();
//     _reconnectAttempts = 0;
//     _setConnectionState(SocketConnectionState.reconnecting);
//     _scheduleReconnect(const Duration(milliseconds: 100));
//   }

//   /// Release all resources used by this client
//   void dispose() {
//     _logEvent('Disposing WebSocket client');
//     _cleanupConnection();
//     _connectivitySubscription?.cancel();
//     _rawMessagesController.close();
//     _connectionStateController.close();
//   }

//   /// Send a raw message through the WebSocket
//   void sendRawMessage(String message) {
//     if (!isConnected || _channel == null) {
//       _logEvent('Cannot send message: not connected');
//       return;
//     }

//     try {
//       _channel!.sink.add(message);
//     } catch (e) {
//       _logEvent('Error sending message: $e');
//       _handleConnectionError(e);
//     }
//   }

//   /// Send a ping message to keep the connection alive
//   void sendPing() {
//     try {
//       final pingMessage = jsonEncode({"type": "ping"});
//       sendRawMessage(pingMessage);
//       _logEvent('Ping sent');
//     } catch (e) {
//       _logEvent('Error sending ping: $e');
//     }
//   }

//   /// Initialize the WebSocket connection
//   void _initializeWebSocket() {
//     try {
//       _logEvent('Connecting to WebSocket: $_webSocketUrl');
//       _channel = WebSocketChannel.connect(Uri.parse(_webSocketUrl));

//       _channel!.stream.listen(
//         _handleMessage,
//         onError: _handleConnectionError,
//         onDone: _handleConnectionClosed,
//         cancelOnError: false,
//       );

//       _setConnectionState(SocketConnectionState.connected);
//       _reconnectAttempts = 0;
//       _lastMessageTime = DateTime.now();

//       // keepalive
//       schedulePing();

//       _logEvent('WebSocket connected successfully');
//     } catch (e) {
//       _logEvent('Error establishing WebSocket connection: $e');
//       _handleConnectionError(e);
//     }
//   }

//   /// Handle incoming WebSocket message
//   void _handleMessage(dynamic data) {
//     final ref = Constants.genRef!;
//     _lastMessageTime = DateTime.now();

//     // Build the two collection channel prefixes we care about
//     final base = 'databases.${ApiConstants.swipeDB}';
//     final convChan =
//         '$base.collections.${ApiConstants.conversationCollectionId}.documents';
//     final msgChan =
//         '$base.collections.${ApiConstants.messageCollectionId}.documents';

//     final SocketEvents webResponse = socketEventsFromJson(data);
//     final String message = data.toString();
//     log.d('Message received: $message');

//     final channels = webResponse.data?.channels ?? const [];

//     final isConversationEvent =
//         channels.any((c) => c.toString().startsWith(convChan));
//     final isMessageEvent =
//         channels.any((c) => c.toString().startsWith(msgChan));

//     if (isConversationEvent || isMessageEvent) {
//       final String userId = HiveStorage.userId.toString();
//       ref.read(chatRoomProvider.notifier).loadChats(userId);
//       ref.read(genChatProvider.notifier).reload();
//       ref
//           .read(matchesViewModelProvider.notifier)
//           .getConversations(userId: userId);
//     }

//     // Emit raw message for any additional listeners
//     _rawMessagesController.add(RawMessage(message));
//   }

//   /// Handle WebSocket connection error
//   void _handleConnectionError(dynamic error) {
//     _logEvent('WebSocket error: $error');
//     _setConnectionState(SocketConnectionState.error);
//     _attemptReconnect();
//   }

//   /// Handle WebSocket connection closure
//   void _handleConnectionClosed() {
//     _logEvent('WebSocket connection closed');
//     if (_connectionState != SocketConnectionState.disconnected) {
//       _attemptReconnect();
//     }
//   }

//   /// Try to reconnect to the WebSocket server
//   void _attemptReconnect() {
//     if (_connectionState == SocketConnectionState.reconnecting) return;

//     _cleanupConnection();

//     if (_reconnectAttempts >= _maxReconnectAttempts) {
//       _logEvent('Max reconnect attempts reached, giving up');
//       _setConnectionState(SocketConnectionState.disconnected);
//       return;
//     }

//     _reconnectAttempts++;
//     _setConnectionState(SocketConnectionState.reconnecting);

//     // Exponential backoff + jitter
//     final baseDelay = _baseReconnectDelay.inMilliseconds;
//     final exponentialDelay = baseDelay * (1 << (_reconnectAttempts - 1));
//     final jitter = (DateTime.now().millisecondsSinceEpoch % 1000) / 1000.0;
//     final delay = (exponentialDelay * (0.5 + jitter)).round();

//     _logEvent('Scheduling reconnect attempt $_reconnectAttempts in ${delay}ms');
//     _scheduleReconnect(Duration(milliseconds: delay));
//   }

//   /// Schedule reconnection attempt
//   void _scheduleReconnect(Duration delay) {
//     _reconnectTimer?.cancel();
//     _reconnectTimer = Timer(delay, () {
//       if (_connectionState == SocketConnectionState.reconnecting) {
//         _initializeWebSocket();
//       }
//     });
//   }

//   /// Schedule ping message
//   void schedulePing() {
//     _pingTimer?.cancel();
//     _pingTimer = Timer.periodic(_pingInterval, (_) {
//       if (isConnected) {
//         sendPing();

//         // Dead connection guard (no messages for ~2.5x interval)
//         final now = DateTime.now();
//         final lastMsg = _lastMessageTime;
//         if (lastMsg != null) {
//           final elapsed = now.difference(lastMsg);
//           if (elapsed > _pingInterval * 2.5) {
//             _logEvent(
//                 'Connection appears dead (no messages for ${elapsed.inSeconds}s), reconnecting');
//             reconnect();
//           }
//         }
//       }
//     });
//   }

//   /// Clean up the current connection
//   void _cleanupConnection() {
//     _pingTimer?.cancel();
//     _pingTimer = null;

//     _reconnectTimer?.cancel();
//     _reconnectTimer = null;

//     if (_channel != null) {
//       try {
//         _channel!.sink.close(status.goingAway);
//       } catch (e) {
//         _logEvent('Error closing WebSocket: $e');
//       }
//       _channel = null;
//     }
//   }

//   /// Set connection state and notify listeners
//   void _setConnectionState(SocketConnectionState state) {
//     if (_connectionState != state) {
//       _connectionState = state;
//       _connectionStateController.add(state);
//     }
//   }

//   /// Connectivity listener
//   void _setupConnectivityListener() {
//     // ✅ Change the type to match the new API
//     _connectivitySubscription = Connectivity()
//         .onConnectivityChanged
//         .listen((List<ConnectivityResult> results) {
//       if (results.isEmpty) return;
//       final ConnectivityResult result = results.first;

//       final hasConnection = result != ConnectivityResult.none;

//       if (hasConnection) {
//         if (_connectionState == SocketConnectionState.disconnected ||
//             _connectionState == SocketConnectionState.error) {
//           _logEvent('Network connectivity restored, attempting to reconnect');
//           _reconnectAttempts = 0;
//           reconnect();
//         }
//       } else {
//         _logEvent('Network connectivity lost');
//         if (_connectionState == SocketConnectionState.connected) {
//           _setConnectionState(SocketConnectionState.error);
//         }
//       }
//     });
//   }

//   void _logEvent(String message) {
//     log.d('AppwriteSocket: $message');
//   }
// }
