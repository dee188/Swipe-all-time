// // lib/logic/presence_notifier.dart
// import 'dart:async';

// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/cores/services/appwrite_db.dart';
// import 'package:swipe/modules/conversations/data/models/presense_model.dart';
// import 'package:swipe/modules/conversations/domain/conversation_vm.dart';

// const presencesCol = '68b61a9700031c6b761f';

// class PresenceNotifier extends StateNotifier<Presence?> {
//   PresenceNotifier(this.ref, this.conversationId) : super(null) {
//     _bindSocketStatus();
//   }

//   final Ref ref;
//   final String conversationId;
//   Timer? _hb;
//   StreamSubscription? _socketStatusSub;

//   String get _userId => ref.read(currentUserIdProvider);
//   String get _docId => '${conversationId}_$_userId';

//   /// Listen directly to AW.socket.status so we can resume/pause heartbeats.
//   void _bindSocketStatus() {
//     final socket = AW.initSocket();
//     _socketStatusSub = socket.status.listen((st) {
//       switch (st) {
//         case SocketStatus.connected:
//           _pulse(online: true);
//           _startHeartbeat();
//           break;
//         case SocketStatus.disconnected:
//         case SocketStatus.error:
//           _stopHeartbeat();
//           break;
//         case SocketStatus.connecting:
//           // No-op, wait for full connection
//           break;
//       }
//     });
//   }

//   Future<void> start() async {
//     await _pulse(online: true);
//     _startHeartbeat();
//   }

//   Future<void> stop() async {
//     _stopHeartbeat();
//     await _pulse(online: false);
//   }

//   void _startHeartbeat() {
//     _hb?.cancel();
//     _hb = Timer.periodic(
//         const Duration(seconds: 25), (_) => _pulse(online: true));
//   }

//   void _stopHeartbeat() {
//     _hb?.cancel();
//     _hb = null;
//   }

//   Future<void> _pulse({required bool online}) async {
//     final repo = ref.read(repoProvider);
//     final now = DateTime.now().millisecondsSinceEpoch;
//     final expires = online
//         ? DateTime.now().add(const Duration(seconds: 60)).millisecondsSinceEpoch
//         : now;

//     final data = {
//       'userId': _userId,
//       'conversationId': conversationId,
//       'lastSeen': now,
//       'expiresAt': expires,
//     };

//     try {
//       await repo.update(
//         collectionId: presencesCol,
//         documentId: _docId,
//         data: data,
//       );
//     } catch (_) {
//       await repo.create(
//         collectionId: presencesCol,
//         documentId: _docId,
//         data: data,
//       );
//     }

//     state = Presence(
//       id: _docId,
//       userId: _userId,
//       conversationId: conversationId,
//       lastSeen: now,
//       expiresAt: expires,
//     );
//   }

//   @override
//   void dispose() {
//     _stopHeartbeat();
//     _socketStatusSub?.cancel(); // ✅ clean up socket subscription
//     super.dispose();
//   }
// }

// final presenceProvider =
//     StateNotifierProvider.family<PresenceNotifier, Presence?, String>(
//   (ref, conversationId) => PresenceNotifier(ref, conversationId),
// );
