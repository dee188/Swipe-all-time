import 'package:swipe/modules/chat/data/model/chat_info.dart';
import 'package:swipe/modules/matches/models/conversation_res.dart';
import 'package:swipe/modules/matches/models/match_response.dart';
import 'package:swipe/modules/matches/models/messages_res.dart';

class MatchesViewState {
  // Loaders
  final bool isFetchingMatches;
  final bool isFetchingConversations;
  final bool isFetchingMessages;
  final bool isSendingMessage;
  final bool isReportingUser;

  // Errors
  final String? errorMessage;
  final int? expectedCount;

  // Data (use your own typed models if you have them)
  final MatchResponseModel? matchesResponse; // GET /matches payload
  final ConversationModel? conversationsResponse; // GET /conversations payload
  final MessagesModel? messagesResponse;
  final List<ConversationItem>? conversationItem;
  final Map<String, List<ChatInfo>>? chatLogs;

  const MatchesViewState({
    this.isFetchingMatches = false,
    this.isFetchingConversations = false,
    this.isFetchingMessages = false,
    this.isSendingMessage = false,
    this.isReportingUser = false,
    this.errorMessage,
    this.matchesResponse,
    this.conversationsResponse,
    this.messagesResponse,
    this.conversationItem,
    this.chatLogs,
    this.expectedCount,
  });

  MatchesViewState copyWith({
    bool? isFetchingMatches,
    bool? isFetchingConversations,
    bool? isFetchingMessages,
    bool? isSendingMessage,
    bool? isReportingUser,
    String? errorMessage,
    MatchResponseModel? matchesResponse,
    ConversationModel? conversationsResponse,
    MessagesModel? messagesResponse,
    Map<String, List<ChatInfo>>? chatLogs,
    List<ConversationItem>? conversationItem,
    int? expectedCount,
  }) {
    return MatchesViewState(
      isFetchingMatches: isFetchingMatches ?? this.isFetchingMatches,
      isFetchingConversations:
          isFetchingConversations ?? this.isFetchingConversations,
      isFetchingMessages: isFetchingMessages ?? this.isFetchingMessages,
      isSendingMessage: isSendingMessage ?? this.isSendingMessage,
      isReportingUser: isReportingUser ?? this.isSendingMessage,
      errorMessage: errorMessage ?? this.errorMessage,
      matchesResponse: matchesResponse ?? this.matchesResponse,
      conversationsResponse:
          conversationsResponse ?? this.conversationsResponse,
      messagesResponse: messagesResponse ?? this.messagesResponse,
      conversationItem: conversationItem ?? this.conversationItem,
      chatLogs: chatLogs ?? this.chatLogs,
      expectedCount: expectedCount ?? this.expectedCount,
    );
  }
}
