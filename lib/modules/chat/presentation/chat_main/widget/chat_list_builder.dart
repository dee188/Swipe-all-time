// chat_list_builder.dart
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/chat/data/model/user_data.dart';
import 'package:swipe/modules/chat/domain/chat_provider.dart';
import 'package:swipe/modules/chat/presentation/chat_main/widget/chat_item_loader_box.dart';
import 'package:swipe/modules/chat/presentation/chat_main/widget/chat_widgets_exporter.dart';
import 'package:swipe/modules/realtime/notifiers/realtime_controller.dart';

class ChatListBuilder extends HookConsumerWidget {
  const ChatListBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatState = ref.watch(genChatProvider);
    final notifier = ref.read(genChatProvider.notifier);

    final conversations = chatState.conversations ?? [];
    final isLoading = chatState.isLoading ?? false;
    final myUserId = HiveStorage.userId ?? '';

    // 🔴 Realtime updates once per mount
    useEffect(() {
      final sub =
          AppWriteRealtimeController.subscribeToRealtime().listen((event) {
        final payload = event.payload;
        if (payload.containsKey('conversationId')) {
          notifier.getMyChatUsers();
        }
      });
      return sub.cancel;
    }, []);

    // 1️⃣ Loading skeleton
    if (isLoading && conversations.isEmpty) {
      return const _ChatListSkeleton();
    }

    // 2️⃣ Empty state
    if (conversations.isEmpty) {
      return const Center(child: ChatRoomEmptyStateBox());
    }

    // 3️⃣ Chat list
    return ListView.separated(
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: conversations.length,
      separatorBuilder: (_, __) => const CustomDivider(),
      itemBuilder: (context, index) {
        final convo = conversations[index];
        final otherId = _getOtherUserId(convo.userIds, myUserId);
        if (otherId == null || otherId.isEmpty) return const SizedBox();

        // ✅ Try cached data first
        final cached = HiveStorage.getCachedChatUser(otherId);
        if (cached != null) {
          final otherUser = UserData(
            id: otherId,
            userId: otherId,
            fullName: cached['name'] ?? otherId,
            profileImg: cached['avatar'] ?? '',
          );
          return ChatItemBox(
            conversation: convo,
            otherUser: otherUser,
            currentUserId: myUserId,
          );
        }

        // 🕓 If not cached — prefetch async and use placeholder instantly
        _prefetchUserProfile(otherId);
        final otherUser = UserData(
            id: otherId, userId: otherId, fullName: 'Loading…', profileImg: '');
        return ChatItemBox(
          conversation: convo,
          otherUser: otherUser,
          currentUserId: myUserId,
        );
      },
    );
  }

  String? _getOtherUserId(List<String> ids, String me) {
    if (ids.isEmpty) return null;
    if (ids.length == 1) return ids.first == me ? null : ids.first;
    return ids.firstWhere((id) => id != me, orElse: () => ids.first);
  }

  Future<void> _prefetchUserProfile(String userId) async {
    final cached = HiveStorage.getCachedChatUser(userId);
    if (cached != null) return;

    final profile = await AppWriteServices.getUserProfileByUserId(userId);
    if (profile != null) {
      final name = profile['name'] ?? profile['username'] ?? 'Unknown';
      final avatar = profile['profileImg'] ?? '';
      await HiveStorage.cacheChatUser(
        userId,
        name,
        avatar,
        cachedAt: DateTime.now(),
      );
    }
  }
}

// Skeleton Loader (static)
class _ChatListSkeleton extends StatelessWidget {
  const _ChatListSkeleton();

  @override
  Widget build(BuildContext context) {
    const count = 6;
    return Skeletonizer(
      enabled: true,
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: count,
        separatorBuilder: (_, __) => const CustomDivider(),
        itemBuilder: (_, __) => ChatItemLoaderBox(
          fullName: "Loading…",
          lastMessage: "Loading last message…",
          time: DateTime.now(),
          avatarFileId: "",
          unread: true,
        ),
      ),
    );
  }
}
// // chat_list_builder.dart (modern design + realtime + unread dot)
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:skeletonizer/skeletonizer.dart';
// import 'package:swipe/core/api_handler/appwrite_service.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/cores/others/local_storage.dart';
// import 'package:swipe/modules/chat/data/model/user_data.dart';
// import 'package:swipe/modules/chat/domain/chat_provider.dart';
// import 'package:swipe/modules/chat/presentation/chat_main/widget/chat_item_loader_box.dart';
// import 'package:swipe/modules/chat/presentation/chat_main/widget/chat_widgets_exporter.dart';
// import 'package:swipe/modules/conversations/data/models/all_models.dart';
// import 'package:swipe/modules/realtime/notifiers/realtime_controller.dart';

// class ChatListBuilder extends HookConsumerWidget {
//   const ChatListBuilder({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final genChat = ref.watch(genChatProvider);
//     final List<Conversation> conversations = genChat.conversations ?? [];
//     final bool isLoading = genChat.isLoading ?? false;
//     final String myUserId = HiveStorage.userId?.toString() ?? '';

//     // 🔴 Realtime updates — refresh chat list when new messages arrive
//     useEffect(() {
//       final sub =
//           AppWriteRealtimeController.subscribeToRealtime().listen((event) {
//         final payload = event.payload;
//         if (payload.containsKey('conversationId')) {
//           ref.read(genChatProvider.notifier).getMyChatUsers();
//         }
//       });
//       return sub.cancel;
//     }, []);

//     // 1️⃣ Loading skeletons
//     if (isLoading && conversations.isEmpty) {
//       const skeletonCount = 6;
//       return Skeletonizer(
//         enabled: true,
//         child: ListView.separated(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: skeletonCount,
//           separatorBuilder: (_, __) => const CustomDivider(),
//           itemBuilder: (_, __) => ChatItemLoaderBox(
//             fullName: "Loading…",
//             lastMessage: "Loading last message…",
//             time: DateTime.now(),
//             avatarFileId: "",
//             unread: true,
//           ),
//         ),
//       );
//     }

//     // 2️⃣ Empty state
//     if (conversations.isEmpty) {
//       final viewportH = MediaQuery.of(context).size.height;
//       return ConstrainedBox(
//         constraints: BoxConstraints(minHeight: viewportH * 0.6),
//         child: const Center(child: ChatRoomEmptyStateBox()),
//       );
//     }

//     // 3️⃣ Chat list
//     return ListView.separated(
//       shrinkWrap: true,
//       physics: const AlwaysScrollableScrollPhysics(),
//       itemCount: conversations.length,
//       separatorBuilder: (_, __) => const CustomDivider(),
//       itemBuilder: (context, index) {
//         final convo = conversations[index];
//         final String otherId = _otherUserId(convo.userIds, myUserId) ?? '';

//         // Fetch profile data for other user
//         return FutureBuilder<Map<String, dynamic>?>(
//           future: otherId.isNotEmpty
//               ? AppWriteServices.getUserProfileByUserId(otherId)
//               : Future.value(null),
//           builder: (context, snapshot) {
//             final profile = snapshot.data;

//             final fullName = profile?['name'] ??
//                 profile?['username'] ??
//                 convo.senderName ??
//                 otherId;

//             final avatarFileId =
//                 profile?['profileImg'] ?? convo.senderImage ?? '';

//             final otherUser = UserData(
//               id: otherId,
//               userId: otherId,
//               fullName: fullName,
//               profileImg: avatarFileId,
//             );

//             // Determine last message model safely
//             Message? lastMsgModel;
//             try {
//               if (convo.lastMessagePreview is Map<String, dynamic>) {
//                 lastMsgModel = Message.fromJson(
//                     convo.lastMessagePreview as Map<String, dynamic>);
//               }
//             } catch (e) {
//               lastMsgModel = null;
//             }

//             return ChatItemBox(
//               conversation: convo,
//               otherUser: otherUser,
//               currentUserId: myUserId,
//               lastMessage: lastMsgModel,
//             );
//           },
//         );
//       },
//     );
//   }

//   // Helper — find the other participant’s ID
//   String? _otherUserId(List<String> userIds, String me) {
//     if (userIds.isEmpty) return null;
//     if (userIds.length == 1) return userIds.first == me ? null : userIds.first;
//     if (userIds.first == me && userIds.length >= 2) return userIds[1];
//     if (userIds.last == me && userIds.length >= 2) return userIds[0];
//     return userIds.firstWhere((u) => u != me, orElse: () => userIds.first);
//   }
// }
