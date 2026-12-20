// // lib/logic/messages_notifier.dart (excerpt)
// import 'package:appwrite/appwrite.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/api_handler/constants.dart';
// import 'package:swipe/cores/services/appwrite_db.dart';
// import 'package:swipe/modules/conversations/data/models/msg_model.dart';
// import 'package:swipe/modules/conversations/domain/conversation_vm.dart';

// const messagesCol = '6897d756003c93cc3a54';

// class MessagesNotifier extends StateNotifier<MessagesState> {
//   MessagesNotifier(this.ref, this.conversationId)
//       : super(const MessagesState()) {
//     _init();
//   }

//   final Ref ref;
//   final String conversationId;
//   RealtimeSubscription? _sub;

//   Future<void> _init() async {
//     state = state.copyWith(loading: true, error: null);
//     final repo = ref.read(repoProvider);

//     final docs = await repo.list(
//       collectionId: messagesCol,
//       queries: [
//         Query.equal('conversationId', conversationId),
//         Query.orderAsc('createdAt'),
//         Query.limit(100),
//       ],
//     );
//     final list = docs.map((d) => ChatMessage.fromMap(d.toMap())).toList();
//     state = state.copyWith(items: list, loading: false);

//     final socket = AW.initSocket();
//     _sub = socket.subscribe([
//       'databases.${ApiConstants.swipeDB}.collections.$messagesCol.documents',
//     ]);
//     _sub!.stream.listen((e) {
//       final p = e.payload;
//       if (p['conversationId'] != conversationId) return;

//       final model = ChatMessage.fromMap(p);
//       final l = [...state.items];
//       final idx = l.indexWhere((m) => m.id == model.id);

//       if (e.events.any((ev) => ev.endsWith('.create'))) {
//         if (idx == -1) l.add(model);
//       } else if (e.events.any((ev) => ev.endsWith('.update'))) {
//         if (idx != -1) l[idx] = model;
//       } else if (e.events.any((ev) => ev.endsWith('.delete'))) {
//         if (idx != -1) l.removeAt(idx);
//       }
//       l.sort((a, b) => a.createdAt.compareTo(b.createdAt));
//       state = state.copyWith(items: l);
//     });
//   }

//   @override
//   void dispose() {
//     _sub?.close();
//     super.dispose();
//   }
// }

// final messagesProvider =
//     StateNotifierProvider.family<MessagesNotifier, MessagesState, String>(
//         (ref, conversationId) {
//   return MessagesNotifier(ref, conversationId);
// });
