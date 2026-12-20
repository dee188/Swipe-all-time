import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/modules/chat/data/model/chat_info.dart';

import 'chat_widgets_exporter.dart';
import 'message_helper.dart';

class ChatImageBox extends StatelessWidget {
  const ChatImageBox({
    super.key,
    required this.isMe,
    required this.chatInfo,
    required this.currentUsername,
  });

  final bool isMe;
  final ChatInfo chatInfo;
  final String currentUsername;

  @override
  Widget build(BuildContext context) {
    final BorderRadius borderRadius = MessageHelper.getMyBorderRadius(
      chatInfo,
    );
    return Stack(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          width: 297.w,
          decoration: BoxDecoration(
            borderRadius: borderRadius,
            color: isMe
                ? HexColor("#6D53F4").withValues(
                    alpha: 0.4,
                  )
                : Colors.white,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SwipeImageWidget(
              imageUrl: chatInfo.attachmentUrl ?? "",
              allowFullScreen: true,
              height: 180,
            ),
          ),
        ),
        buildMessageTimestamp(chatInfo, isMe),
      ],
    );
  }
}
