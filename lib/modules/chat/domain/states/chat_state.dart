// gen_chat_state.dart
import 'package:swipe/modules/conversations/data/models/all_models.dart';

class GenChatState {
  final bool? isLoading;
  final int? expectedCount;
  final List<Conversation>? conversations;

  GenChatState({this.isLoading, this.expectedCount, this.conversations});

  GenChatState copyWith({
    bool? isLoading,
    int? expectedCount,
    List<Conversation>? conversations,
  }) {
    return GenChatState(
      isLoading: isLoading ?? this.isLoading,
      expectedCount: expectedCount ?? this.expectedCount,
      conversations: conversations ?? this.conversations,
    );
  }
}
