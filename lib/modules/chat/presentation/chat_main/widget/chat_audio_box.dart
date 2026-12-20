import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/animations/fade_in_animation.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/audio_handler/audio_player.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/chat/data/model/chat_info.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';

import 'chat_widgets_exporter.dart';
import 'message_helper.dart';

class ChatAudioBox extends ConsumerStatefulWidget {
  final bool isMe;
  final ChatInfo chatInfo;

  const ChatAudioBox({
    super.key,
    required this.isMe,
    required this.chatInfo,
  });

  @override
  ChatAudioBoxState createState() => ChatAudioBoxState();
}

class ChatAudioBoxState extends ConsumerState<ChatAudioBox> {
  PlayerController? audioController;
  String playTime = "00:00";
  bool isPlaying = false;
  @override
  Widget build(BuildContext context) {
    // bool isPlaying = audioController?.playerState.isPlaying ?? false;
    final BorderRadius borderRadius = MessageHelper.getMyBorderRadius(
      widget.chatInfo,
    );
    final roomState = ref.watch(chatRoomProvider);
    bool canShowTime =
        roomState.currentShowTimeId == widget.chatInfo.conversationId;

    return Column(
      crossAxisAlignment:
          widget.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              width: context.deviceWidth * .65,
              height: 70,
              decoration: BoxDecoration(
                borderRadius: borderRadius,
                color: widget.isMe
                    ? HexColor("#6D53F4").withValues(
                        alpha: 0.4,
                      )
                    : Colors.white,
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.transparent,
                    child: IconBuilder(
                      size: isPlaying ? 25 : 45.96,
                      noColor: true,
                      iconPath: isPlaying
                          ? AppImage.pauseIcon
                          : AppImage.audioPlayIcon,
                      onTapped: () {
                        if (audioController?.playerState.isPlaying == true) {
                          audioController?.pausePlayer();
                          isPlaying = false;
                          setState(() {});
                        } else {
                          audioController?.startPlayer();
                          isPlaying = true;
                          setState(() {});
                        }
                      },
                    ),
                  ),
                  addHorizontalSpacing(4),
                  Expanded(
                    child: AudioPlayerBox(
                      indicatorColor: context.borderColor,
                      audioUrl: HelperFunctions.getFileUrl(
                        fileId: widget.chatInfo.attachmentUrl.toString(),
                        bucketId: ApiConstants.chatBucketId,
                      ),
                      fileId: widget.chatInfo.conversationId,
                      onTimeUpdate: (time) {
                        playTime = time;
                        setState(() {});
                      },
                      controllerHandler: (controller) {
                        audioController = controller;
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 14,
              left: 62,
              child: CustomText(
                text: playTime,
                size: 12.sp,
                fontFamily: "Lato",
                color: context.primaryColor,
              ),
            ),
          ],
        ),
        if (canShowTime)
          FadeAnimator(
              child: buildMessageTimestamp(widget.chatInfo, widget.isMe)),
      ],
    );
  }
}
