import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/chat/domain/states/chat_room_state.dart';
import 'package:swipe/modules/chat/domain/chat_room.dart';

class ChatAttachmentBox extends ConsumerWidget {
  final String label, svgPath;
  const ChatAttachmentBox({
    super.key,
    required this.label,
    required this.svgPath,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDocument = label == "Documents";
    return Column(
      children: [
        GestureDetector(
          onTap: () {
            ref
                .read(chatRoomProvider.notifier)
                .pickFile(isDocument: isDocument);
          },
          child: Container(
            height: 59,
            width: 61,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(6),
              color: HexColor("#F3F6F6"),
            ),
            child: IconBuilder(
              iconPath: svgPath, // ✅ use iconPath consistently
              noColor: true,
            ),
          ),
        ),
        addVerticalSpacing(AppSpacing.medium),
        CustomText(
          text: label,
          color: context.textBlackColor,
        )
      ],
    );
  }
}

List<Widget> unRecordChatActionsBox(
  BuildContext context,
  WidgetRef ref,
  ChatRoomState chatRoomState,
) {
  return [
    Expanded(
      child: Container(
        height: 50,
        padding: EdgeInsets.symmetric(horizontal: AppSpacing.small),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(width: 1, color: context.borderColor),
        ),
        child: Row(
          children: [
            Expanded(
              child: Center(
                child: TextField(
                  cursorColor: context.blackColor,
                  controller: chatRoomState.textController,
                  style: GoogleFonts.lato(
                    color: context.blackColor,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: "Write your message",
                    hintStyle: GoogleFonts.lato(
                      color: HexColor("#797C7B"),
                      fontSize: 12,
                    ),
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    addHorizontalSpacing(AppSpacing.small),
  ];
}
