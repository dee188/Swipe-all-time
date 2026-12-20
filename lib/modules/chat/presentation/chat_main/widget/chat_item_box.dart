// chat_item_box.dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/appwrite_service.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/chat/data/model/user_data.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/chat/presentation/chat_main/view/chat_views_exporter.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';

class ChatItemBox extends ConsumerWidget {
  final Conversation conversation;
  final UserData otherUser;
  final String currentUserId;
  final Message? lastMessage;

  const ChatItemBox({
    super.key,
    required this.conversation,
    required this.otherUser,
    required this.currentUserId,
    this.lastMessage,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = otherUser.fullName?.trim().isNotEmpty == true
        ? otherUser.fullName!
        : 'Swipe User';
    final profileImg = otherUser.profileImg ?? '';

    final preview = _messagePreview(conversation, lastMessage);
    final timeLabel = _formatTime(conversation);
    final isUnread = !(lastMessage?.readBy.contains(currentUserId) ?? false);

    Future<void> openChat() async {
      try {
        await AppWriteServices.markMessagesAsRead(
          conversationId: conversation.id,
          userId: currentUserId,
        );
      } catch (e) {
        log.e("markMessagesAsRead failed: $e");
      }

      ref.read(chatRoomProvider.notifier).preInitializeRoom(
            conversation: conversation,
            currentUser: UserData(
              id: currentUserId,
              userId: currentUserId,
              fullName: null,
            ),
            otherUser: otherUser,
          );

      Get.toNamed(Routes.chatRoomScreen);
    }

    return InkWell(
      onTap: openChat,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
          vertical: 10,
        ),
        child: Row(
          children: [
            ChatImage(imageUrl: profileImg, size: 44.sp),
            addHorizontalSpacing(AppSpacing.medium),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomText(
                          text: name,
                          weight: FontWeight.w600,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          size: 16.sp,
                          color: context.textBlackColor,
                        ),
                        addVerticalSpacing(4),
                        CustomText(
                          text: preview,
                          color: context.textGreyColor,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          size: 14.sp,
                        ),
                      ],
                    ),
                  ),
                  addHorizontalSpacing(AppSpacing.medium),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        height: 10,
                        width: 10,
                        decoration: BoxDecoration(
                          color: isUnread
                              ? context.secondaryColor
                              : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      addVerticalSpacing(AppSpacing.small),
                      CustomText(
                        text: timeLabel,
                        size: 12.sp,
                        color: context.textGreyColor,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _messagePreview(Conversation convo, Message? msg) {
    String text = convo.lastMessagePreview.trim();
    if (text.isEmpty && msg != null) {
      if ((msg.attachmentType?.isNotEmpty ?? false)) {
        return "[${(msg.attachmentType ?? 'file').toUpperCase()}]";
      } else if (msg.text.trim().isNotEmpty) {
        return msg.text.trim();
      }
    }
    return text.isEmpty ? "Say hi 👋" : text;
  }

  String _formatTime(Conversation convo) {
    final ts = convo.lastMessageAt == 0 ? convo.createdAt : convo.lastMessageAt;
    final dt = DateTime.fromMillisecondsSinceEpoch(ts);
    return DateFormat('hh:mm a').format(dt);
  }
}
// import 'package:flutter/material.dart';
// import 'package:flutter_hooks/flutter_hooks.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:get/get.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:intl/intl.dart';
// import 'package:swipe/config/route/app_router.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/api_handler/appwrite_service.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/widget/core_widget_exporter.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/chat/data/model/user_data.dart';
// import 'package:swipe/modules/chat/domain/chat_room.dart';
// import 'package:swipe/modules/chat/presentation/chat_main/view/chat_room_view.dart';
// import 'package:swipe/modules/conversations/data/models/all_models.dart';

// class ChatItemBox extends HookConsumerWidget {
//   final Conversation conversation;
//   final UserData otherUser;
//   final String currentUserId;
//   final Message? lastMessage;

//   const ChatItemBox({
//     super.key,
//     required this.conversation,
//     required this.otherUser,
//     required this.currentUserId,
//     this.lastMessage,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final String roomId = conversation.id;
//     final otherId = otherUser.id?.toString() ?? '';

//     // ✅ Fetch user profile (cached with hooks)
//     final profileFuture = useMemoized(
//       () => otherId.isNotEmpty
//           ? AppWriteServices.getUserProfileByUserId(otherId)
//           : Future.value(null),
//       [otherId],
//     );
//     final profileSnapshot = useFuture(profileFuture);
//     final profileData = profileSnapshot.data;

//     final displayName = profileData?['name'] ??
//         profileData?['username'] ??
//         otherUser.fullName ??
//         'Unknown';
//     final profileImageId =
//         profileData?['profileImg'] ?? otherUser.profileImg ?? '';

//     log.d('ChatItemBox build: roomId=$roomId, displayName=$displayName');

//     // 🧠 Message Preview
//     String preview = conversation.lastMessagePreview.trim();
//     if (preview.isEmpty && lastMessage != null) {
//       if ((lastMessage!.attachmentType?.isNotEmpty ?? false)) {
//         preview = "[${(lastMessage!.attachmentType ?? 'file').toUpperCase()}]";
//       } else if ((lastMessage!.text).trim().isNotEmpty) {
//         preview = lastMessage!.text.trim();
//       }
//     }
//     if (preview.isEmpty) preview = "Say hi 👋";

//     // 🕓 Time Formatting
//     final DateTime sentAt = DateTime.fromMillisecondsSinceEpoch(
//       conversation.lastMessageAt == 0
//           ? conversation.createdAt
//           : conversation.lastMessageAt,
//     );
//     final String timeLabel = DateFormat('hh:mm a').format(sentAt);

//     // 🟣 Unread Logic — based on last message's readBy array
//     final bool isUnread =
//         (!(lastMessage?.readBy.contains(currentUserId) ?? false));

//     // 🧭 On Tap — open chat + mark as read
//     Future<void> onOpenChat() async {
//       try {
//         await AppWriteServices.markMessagesAsRead(
//           conversationId: conversation.id,
//           userId: currentUserId,
//         );
//         log.i(
//             "Marked conversation ${conversation.id} as read for user $currentUserId");
//       } catch (e, st) {
//         log.e("markMessagesAsRead failed: $e\n$st");
//       }

//       // Pre-initialize chat room and navigate
//       ref.read(chatRoomProvider.notifier).preInitializeRoom(
//             conversation: conversation,
//             currentUser: UserData(
//               id: currentUserId,
//               userId: currentUserId,
//               fullName: null,
//             ),
//             otherUser: otherUser,
//           );

//       Get.toNamed(Routes.chatRoomScreen);
//     }

//     return InkWell(
//       onTap: onOpenChat,
//       splashColor: Colors.transparent,
//       highlightColor: Colors.transparent,
//       child: Padding(
//         padding: EdgeInsets.symmetric(
//           horizontal: Constants.pageHorizontalPadding,
//           vertical: 10,
//         ),
//         child: Row(
//           children: [
//             // 👤 Profile Image
//             ChatImage(
//               imageUrl: profileImageId,
//               size: context.isSmallDevice ? 38.sp : 44.sp,
//             ),
//             addHorizontalSpacing(AppSpacing.medium),

//             // 🧾 Name + Message
//             Expanded(
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         CustomText(
//                           text: displayName,
//                           weight: FontWeight.w600,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           size: 16.sp,
//                           color: context.textBlackColor,
//                           fontFamily: "Lato",
//                         ),
//                         addVerticalSpacing(4),
//                         CustomText(
//                           text: preview,
//                           color: context.textGreyColor,
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                           size: 14.sp,
//                           fontFamily: "Lato",
//                         ),
//                       ],
//                     ),
//                   ),

//                   // 🕓 Time + Unread Dot
//                   addHorizontalSpacing(AppSpacing.medium),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       AnimatedOpacity(
//                         opacity: isUnread ? 1 : 0,
//                         duration: const Duration(milliseconds: 250),
//                         child: Container(
//                           height: 10,
//                           width: 10,
//                           decoration: BoxDecoration(
//                             color: context.secondaryColor,
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ),
//                       addVerticalSpacing(AppSpacing.small),
//                       CustomText(
//                         text: timeLabel,
//                         weight: FontWeight.w500,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         size: 12.sp,
//                         color: context.textGreyColor,
//                         fontFamily: "Lato",
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
