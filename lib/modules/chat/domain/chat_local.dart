import 'package:flutter/material.dart' show BuildContext;
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/custom_dialog.dart';
import 'package:swipe/modules/chat/presentation/chat_main/widget/swiped_user_dialog_box.dart';

final localChatProvider = StateNotifierProvider((ref) {
  return LocalChatNotifier();
});

class LocalChatNotifier extends StateNotifier<LocalChatState> {
  LocalChatNotifier() : super(LocalChatState());

  void openSwipedUserDialog(BuildContext context) {
    showCustomDialog(
      context,
      child: SwipedUserDialogBox(),
    );
  }
}

class LocalChatState {}
