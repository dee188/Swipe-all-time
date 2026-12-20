import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/chat/domain/states/stories_state.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';
import 'package:swipe/modules/home/views/status_and_likes/widget/status_widget_exporter.dart';

List<String> toUseBlack = ["#ffffff", "#33FF57", "#FFC300"];

class CreateTextStatusView extends StatefulHookConsumerWidget {
  const CreateTextStatusView({super.key});

  @override
  ConsumerState<CreateTextStatusView> createState() =>
      _CreateTextStatusViewState();
}

class _CreateTextStatusViewState extends ConsumerState<CreateTextStatusView> {
  final TextEditingController _textController = TextEditingController();

  void _addEmoji(String emoji) {
    final cursorPosition = _textController.selection.baseOffset;
    if (cursorPosition == -1) {
      _textController.text += emoji;
    } else {
      final text = _textController.text;
      _textController.text = text.substring(0, cursorPosition) +
          emoji +
          text.substring(cursorPosition);
      _textController.selection = TextSelection.fromPosition(
          TextPosition(offset: cursorPosition + emoji.length));
    }
  }

  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> canProceed = useState(false);
    final StoriesState statusStates = ref.watch(statusProvider);
    Color bgColor = HexColor(statusStates.backgroundColor);
    Color textColor = toUseBlack.contains(statusStates.backgroundColor)
        ? Colors.black
        : Colors.white;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(0),
        child: AppBar(
          backgroundColor: bgColor,
          automaticallyImplyLeading: false,
        ),
      ),
      backgroundColor: bgColor,
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SafeArea(
          bottom: false,
          child: Column(children: [
            addVerticalSpacing(AppSpacing.large),
            TextStatusActionButtonRow(
              onEmojiPicked: (value) => _addEmoji(
                value,
              ),
            ),
            Expanded(
              child: Center(
                child: TextField(
                  controller: _textController,
                  textAlign: TextAlign.center,
                  cursorColor: textColor,
                  maxLines: null,
                  style: GoogleFonts.lato(
                    color: textColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                  ),
                  decoration: InputDecoration(
                    hintText: "Type a status_and_likes",
                    hintStyle: GoogleFonts.lato(
                      color: textColor.withValues(alpha: 0.7),
                      fontSize: 24,
                    ),
                    border: InputBorder.none,
                  ),
                  onChanged: (val) {
                    canProceed.value = val.trim().isNotEmpty;
                  },
                ),
              ),
            ),
          ]),
        ),
      ),
      bottomNavigationBar: SwipeButton(
        width: 200,
        text: "Save",
        onClick: canProceed.value ? () {} : null,
      ).paddingOnly(
        left: Constants.pageHorizontalPadding,
        right: Constants.pageHorizontalPadding,
        bottom: AppSpacing.large,
      ),
    );
  }
}
