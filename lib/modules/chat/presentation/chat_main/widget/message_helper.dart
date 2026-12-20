import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/modules/chat/data/model/chat_info.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';

class MessageHelper {
  static List<Conversation> messages = [];
  static double getMyTopSpace(ChatInfo chatInfo) {
    const double smallSpace = 2;
    const double largeSpace = 16;

    // Clone and sort the messages list
    List<ChatInfo> sortedMessages = List.from(messages);
    sortMessagesByDate(sortedMessages);

    // Find the index of the current message
    int messageIndex = sortedMessages
        .indexWhere((e) => e.conversationId == chatInfo.conversationId);

    bool isFirst = messageIndex == 0;

    // Determine the previous message if available
    ChatInfo? prev = isFirst ? null : sortedMessages[messageIndex - 1];

    // Check if the previous message is from the same day
    bool isPrevSameDay = prev != null
        ? chatInfo.createdAt.difference(prev.createdAt).inMinutes < 1
        : false;
    bool isPrevSameUser = prev?.senderId == chatInfo.senderId;
    // Calculate top space based on conditions

    if (isFirst) {
      return smallSpace; // Larger space for the first message
    } else {
      return (isPrevSameDay && isPrevSameUser) ? smallSpace : largeSpace;
    }
  }

  static bool canShowImage(ChatInfo chatInfo) {
    // Clone and sort the messages list
    final List<ChatInfo> sortedMessages = List.from(messages)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    // Find the index of the current message
    final int messageIndex = sortedMessages
        .indexWhere((e) => e.conversationId == chatInfo.conversationId);
    if (messageIndex == -1) return true; // Default to true if not found

    final bool isLast = messageIndex == sortedMessages.length - 1;

    // Handle single message case (both first and last)
    if (isLast) return true;

    // Determine the previous and next messages

    final ChatInfo? next = isLast ? null : sortedMessages[messageIndex + 1];

    final bool isNextSameUser = next?.senderId == chatInfo.senderId;

    final bool isNextSameDay = isNextSameUser &&
        next!.createdAt.difference(chatInfo.createdAt).inSeconds < 60;

    // Logical conditions for showing the image
    if (!isNextSameDay) return true;

    return false;
  }

  static void sortMessagesByDate(List<ChatInfo> messages,
      {bool ascending = true}) {
    messages.sort((a, b) {
      if (ascending) {
        return a.createdAt.compareTo(b.createdAt);
      } else {
        return DateFormat("dd-MM-y").format(b.createdAt).compareTo(
              DateFormat("dd-MM-y").format(a.createdAt),
            ); // Descending order (newer to older)
      }
    });
  }

  static BorderRadius getMyBorderRadius(
    ChatInfo chatInfo,
  ) {
    const double cornerRadius = 12;
    const double smallRadius = 0;
    const double fullRadius = 12;

    final bool isMe =
        Constants.genRef!.read(chatRoomProvider).currentUser!.userId ==
            chatInfo.senderId;

    // Clone and sort messages
    final List<ChatInfo> sortedMessages = List.from(messages)
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    // Find the index of the current message
    final int messageIndex = sortedMessages
        .indexWhere((e) => e.conversationId == chatInfo.conversationId);
    // log.d("::::THe border index is ::: $messageIndex");
    if (messageIndex == -1) return BorderRadius.circular(fullRadius);

    final bool isFirst = messageIndex == 0;
    final bool isLast = messageIndex == sortedMessages.length - 1;

    // Single message case
    if (isFirst && isLast) return BorderRadius.circular(fullRadius);

    // Determine previous and next messages
    final ChatInfo? prev = isFirst ? null : sortedMessages[messageIndex - 1];
    final ChatInfo? next = isLast ? null : sortedMessages[messageIndex + 1];

    final bool isPrevSameUser = prev?.senderId == chatInfo.senderId;
    final bool isNextSameUser = next?.senderId == chatInfo.senderId;

    final bool isPrevSameTime = isPrevSameUser &&
        chatInfo.createdAt.difference(prev!.createdAt).inSeconds < 59;
    final bool isNextSameTime = isNextSameUser &&
        next!.createdAt.difference(chatInfo.createdAt).inSeconds < 59;

    // Calculate corner radii
    final double topRight = !isMe
        ? cornerRadius
        : (isFirst || !isPrevSameUser)
            ? cornerRadius
            : isPrevSameTime
                ? smallRadius
                : cornerRadius;

    final double topLeft = isFirst || !isPrevSameUser
        ? (cornerRadius)
        : (isPrevSameTime ? (isMe ? cornerRadius : smallRadius) : cornerRadius);

    final double bottomRight = isLast || !isNextSameUser
        ? cornerRadius
        : (isNextSameTime ? (isMe ? smallRadius : cornerRadius) : cornerRadius);

    final double bottomLeft = isLast || !isNextSameUser
        ? cornerRadius
        : (isNextSameTime ? (isMe ? cornerRadius : smallRadius) : cornerRadius);

    return BorderRadius.only(
      topRight: Radius.circular(topRight),
      topLeft: Radius.circular(topLeft),
      bottomRight: Radius.circular(bottomRight),
      bottomLeft: Radius.circular(bottomLeft),
    );
  }

  static bool containsOnlyEmoji(String text) {
    // Regular expression to match emoji characters
    final emojiPattern = RegExp(
      r'^(?:[\u{1F600}-\u{1F64F}]|[\u{1F300}-\u{1F5FF}]|[\u{1F680}-\u{1F6FF}]|'
      r'[\u{1F700}-\u{1F77F}]|[\u{1F1E6}-\u{1F1FF}]|[\u{2600}-\u{26FF}]|'
      r'[\u{2700}-\u{27BF}]|[\u{1F900}-\u{1F9FF}]|[\u{1FA70}-\u{1FAFF}]|'
      r'[\u{1F000}-\u{1FFFF}])+$',
      unicode: true,
    );

    // Check if the input matches the emoji pattern completely
    return emojiPattern.hasMatch(text);
  }
}
