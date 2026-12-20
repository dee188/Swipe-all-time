import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:swipe/modules/chat/data/model/user_data.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';

class ChatRoomState {
  /// Current room (single conversation)
  final Conversation? conversation;

  /// Messages for the current room
  final List<Message>? messages;

  final bool isLoading;
  final bool isReportingUser;
  final String? roomId;
  final String? currentShowTimeId;
  final UserData? currentUser;
  final UserData? otherUser;
  final bool showDocumentPicker;
  final ScrollController? scrollController;
  final TextEditingController? textController;
  final XFile? pickedFile;

  ChatRoomState({
    this.conversation,
    this.messages,
    this.isReportingUser = false,
    required this.isLoading,
    this.scrollController,
    this.roomId,
    this.currentShowTimeId,
    this.currentUser,
    this.otherUser,
    this.showDocumentPicker = false,
    this.textController,
    this.pickedFile,
  });

  ChatRoomState copyWith({
    Conversation? conversation,
    List<Message>? messages,
    bool? isLoading,
    bool? isReportingUser,
    UserData? currentUser,
    UserData? otherUser,
    bool? showDocumentPicker,
    XFile? pickedFile,
    String? roomId,
    dynamic currentShowTimeId,
    ScrollController? scrollController,
    TextEditingController? textController,
  }) {
    return ChatRoomState(
      conversation: conversation ?? this.conversation,
      messages: messages ?? this.messages,
      isLoading: isLoading ?? this.isLoading,
      isReportingUser: isReportingUser ?? this.isReportingUser,
      pickedFile: pickedFile ?? this.pickedFile,
      showDocumentPicker: showDocumentPicker ?? this.showDocumentPicker,
      scrollController: scrollController ?? this.scrollController,
      textController: textController ?? this.textController,
      roomId: roomId ?? this.roomId,
      currentUser: currentUser ?? this.currentUser,
      otherUser: otherUser ?? this.otherUser,
      currentShowTimeId: currentShowTimeId ?? this.currentShowTimeId,
    );
  }
}
