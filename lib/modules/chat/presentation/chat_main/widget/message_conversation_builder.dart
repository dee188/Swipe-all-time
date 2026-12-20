import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';
import 'package:swipe/modules/realtime/notifiers/all_realtime_notifers.dart';

class MessageConversationBuilder extends HookConsumerWidget {
  const MessageConversationBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatRoom = ref.watch(chatRoomProvider);
    final conversationId = chatRoom.roomId ?? '';
    final me = HiveStorage.userId?.toString() ?? '';
    final all = ref.watch(messagesProvider);

    final messages = useMemoized(() {
      final filtered =
          all.where((m) => m.conversationId == conversationId).toList();
      filtered.sort((a, b) => a.createdDateTime.compareTo(b.createdDateTime));
      return filtered;
    }, [all, conversationId]);

    if (conversationId.isEmpty || messages.isEmpty) {
      return const SizedBox.shrink();
    }

    // 👇 Just a column (no controller, no scrolling)
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _buildChatList(messages, me, context),
    );
  }

  /// Builds messages + date dividers
  List<Widget> _buildChatList(
      List<Message> messages, String me, BuildContext context) {
    final List<Widget> widgets = [];
    String? lastDateLabel;

    for (final msg in messages) {
      final date = msg.createdDateTime;
      final String dateLabel = _friendlyDateLabel(date);

      // Show new date header if day changes
      if (dateLabel != lastDateLabel) {
        widgets.add(_DateHeader(label: dateLabel));
        lastDateLabel = dateLabel;
      }

      widgets.add(
        Padding(
          padding: EdgeInsets.symmetric(vertical: 4.h),
          child: Align(
            alignment: msg.senderId == me
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: ChatBubble(
              message: msg,
              isMe: msg.senderId == me,
            ),
          ),
        ),
      );
    }

    widgets.add(SizedBox(height: 12.h));
    return widgets;
  }

  /// returns "Today", "Yesterday", or formatted date
  String _friendlyDateLabel(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt).inDays;
    if (diff == 0) return "Today";
    if (diff == 1) return "Yesterday";
    return DateFormat("MMMM d, yyyy").format(dt);
  }
}

class _DateHeader extends StatelessWidget {
  final String label;
  const _DateHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      child: Center(
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
          decoration: BoxDecoration(
            color: context.ashColor.withValues(alpha: .2),
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: CustomText(
            text: label,
            size: 12.sp,
            weight: FontWeight.w500,
            color: context.textGreyColor,
          ),
        ),
      ),
    );
  }
}

class ChatBubble extends StatelessWidget {
  final Message message;
  final bool isMe;
  const ChatBubble({super.key, required this.message, required this.isMe});

  @override
  Widget build(BuildContext context) {
    final bubbleColor =
        isMe ? context.secondaryColor : context.ashColor.withValues(alpha: .1);
    final textColor = context.textBlackColor;

    final radius = Radius.circular(14);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: radius,
        topRight: isMe ? Radius.circular(4.r) : radius,
        bottomLeft: isMe ? radius : Radius.circular(4.r),
        bottomRight: radius,
      ),
    );

    final text = (message.text).trim();

    return ConstrainedBox(
      constraints: BoxConstraints(maxWidth: 1.sw * .65),
      child: Material(
        color: bubbleColor,
        shape: shape,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (text.isNotEmpty)
                CustomText(
                  text: text,
                  color: textColor,
                  size: 15.sp,
                  letterHeight: 1.h,
                ),
              if (text.isNotEmpty) const SizedBox(height: 4),
              CustomText(
                text: _ts(message),
                color: textColor.withValues(alpha: .7),
                size: 10.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ts(Message m) {
    final dt = m.createdDateTime;
    return HelperFunctions.formatTime(dt);
  }
}
