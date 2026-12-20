import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/animations/fade_in_animation.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/chat/data/model/chat_info.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';

import 'chat_box_time_builder.dart';
import 'message_helper.dart';

class PlainMessageBox extends ConsumerWidget {
  const PlainMessageBox({
    super.key,
    required this.chatInfo,
    required this.isMe,
  });

  final ChatInfo chatInfo;
  final bool isMe;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String messageText = chatInfo.text ?? '';
    final bool isOnlyEmoji = MessageHelper.containsOnlyEmoji(messageText);

    final EdgeInsets padding = _boxPadding(isOnlyEmoji);

    final BorderRadius? borderRadius =
        isOnlyEmoji ? null : MessageHelper.getMyBorderRadius(chatInfo);
    final roomState = ref.watch(chatRoomProvider);
    bool canShowTime = roomState.currentShowTimeId == chatInfo.conversationId;

    return Column(
      crossAxisAlignment:
          isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () {
            ref.read(chatRoomProvider.notifier).updateChatState({
              "currentShowTimeId": chatInfo.conversationId,
            });
          },
          child: Container(
            padding: padding,
            constraints: BoxConstraints(
              maxWidth: context.deviceWidth * .65,
            ),
            decoration: isOnlyEmoji
                ? null
                : BoxDecoration(
                    borderRadius: borderRadius,
                    color: isMe ? context.primaryColor : context.whiteColor,
                  ),
            child: isOnlyEmoji
                ? FittedBox(
                    child: CustomText(
                      text: messageText,
                      size: messageText.characters.length == 1
                          ? 80
                          : messageText.characters.length == 2
                              ? 50
                              : 30,
                    ),
                  )
                : CustomText(
                    text: messageText,
                    size: 17,
                    letterSpacing: -.3,
                    fontFamily: "Lato",
                    color: isMe
                        ? ThemeColors.textWhiteColor
                        : context.textBlackColor,
                  ),
          ),
        ),
        if (canShowTime)
          FadeAnimator(
            child: buildMessageTimestamp(
              chatInfo,
              isMe,
            ),
          ),
      ],
    );
  }

  EdgeInsets _boxPadding(bool isOnlyEmoji) {
    return isOnlyEmoji ? EdgeInsets.zero : EdgeInsets.all(10);
  }
}
