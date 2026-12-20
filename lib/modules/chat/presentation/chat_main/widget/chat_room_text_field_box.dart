import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/audio_handler/audio_info_state.dart';
import 'package:swipe/core/audio_handler/audio_provider.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';
import 'package:swipe/modules/chat/domain/states/chat_room_state.dart';

import 'chat_attachment_box.dart';
import 'chat_room_extra_box.dart';

class ChatRoomTextFieldBox extends ConsumerWidget {
  const ChatRoomTextFieldBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chatRoomState = ref.watch(chatRoomProvider);
    final recordingState = ref.watch(audioPlayerProvider);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 800),
          curve: Curves.linear,
          width: double.infinity,
          alignment: Alignment.center,
          color: context.backgroundColor,
          padding: EdgeInsets.only(
            left: Constants.pageHorizontalPadding,
            right: Constants.pageHorizontalPadding,
            top: AppSpacing.xSmall,
            bottom: AppSpacing.large,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ChatActionsRow(
                chatRoomState: chatRoomState,
                recordingState: recordingState,
              ),
              if (chatRoomState.showDocumentPicker)
                const ChatAttachmentOptions(),
            ],
          ),
        ),
      ],
    );
  }
}

class ChatActionsRow extends HookConsumerWidget {
  final ChatRoomState chatRoomState;
  final AudioInfoState recordingState;

  const ChatActionsRow({
    super.key,
    required this.chatRoomState,
    required this.recordingState,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canSendMessage = useState<bool>(
      chatRoomState.textController?.text.isNotEmpty ?? false,
    );

    useEffect(() {
      void listener() {
        canSendMessage.value =
            chatRoomState.textController?.text.isNotEmpty ?? false;
      }

      final ctrl = chatRoomState.textController;
      ctrl?.addListener(listener);
      return () => ctrl?.removeListener(listener);
    }, [chatRoomState.textController]);

    final stateName = recordingState.recordingState.name;
    final String todo = _getAudioAction(stateName);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (recordingState.recordingState == RecordingState.idle ||
            recordingState.recordingState == RecordingState.completed)
          ...unRecordChatActionsBox(context, ref, chatRoomState)
        else
          const Expanded(child: ChatIsRecordingBox()),
        if (!canSendMessage.value)
          IconBuilder(
            iconPath: AppImage.mic1Icon, // ✅ iconPath
            size: 30,
            onTapped: () {
              ref.read(chatRoomProvider.notifier).handleRecording(todo);
            },
          ),
        if (stateName == "paused" ||
            stateName == "recording" ||
            canSendMessage.value) ...[
          addHorizontalSpacing(AppSpacing.medium),
          IconBuilder(
            iconPath: AppImage.sendIcon, // ✅ iconPath
            noColor: true,
            size: 40.sp,
            onTapped: () {
              ref.read(chatRoomProvider.notifier).handleSend();
            },
          ),
        ],
      ],
    );
  }

  String _getAudioAction(String state) {
    switch (state) {
      case "idle":
        return "start";
      case "recording":
        return "pause";
      case "paused":
        return "resume";
      default:
        return "start";
    }
  }
}

class ChatAttachmentOptions extends StatelessWidget {
  const ChatAttachmentOptions({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        addVerticalSpacing(AppSpacing.large),
        Row(
          children: [
            addHorizontalSpacing(AppSpacing.medium),
            ChatAttachmentBox(
              svgPath: AppImage.photoAlbumIcon,
              label: "Photos/Videos",
            ),
            addHorizontalSpacing(AppSpacing.xLarge),
            ChatAttachmentBox(
              svgPath: AppImage.documentsIcon,
              label: "Documents",
            ),
          ],
        ),
        addVerticalSpacing(AppSpacing.medium),
      ],
    );
  }
}
