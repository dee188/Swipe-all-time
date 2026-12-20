// ----------------------------
// 🟢 Matches
// ----------------------------
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/conversations/data/models/all_models.dart';
import 'package:swipe/modules/realtime/models/match_model.dart';
import 'package:swipe/modules/realtime/models/presence_model.dart';
import 'package:swipe/modules/realtime/models/story_model.dart';
import 'package:swipe/modules/realtime/models/story_views_model.dart';
import 'package:swipe/modules/realtime/models/swipe_model.dart';

// Matches
final matchesProvider =
    StateNotifierProvider<MatchesNotifier, List<MatchModel>>(
  (ref) => MatchesNotifier(),
);

class MatchesNotifier extends StateNotifier<List<MatchModel>> {
  MatchesNotifier() : super([]);
  void addOrUpdate(MatchModel match) {
    final idx = state.indexWhere((m) => m.id == match.id);
    if (idx >= 0) {
      state[idx] = match;
      state = [...state];
    } else {
      state = [...state, match];
    }
  }
}

// Swipes
final swipesProvider = StateNotifierProvider<SwipesNotifier, List<SwipeModel>>(
  (ref) => SwipesNotifier(),
);

class SwipesNotifier extends StateNotifier<List<SwipeModel>> {
  SwipesNotifier() : super([]);
  void add(SwipeModel swipe) => state = [...state, swipe];
  void addOrUpdate(SwipeModel swipe) {
    final idx = state.indexWhere((s) => s.id == swipe.id);
    if (idx >= 0) {
      state[idx] = swipe;
      state = [...state];
    } else {
      state = [...state, swipe];
    }
  }
}

// Stories
final storiesProvider =
    StateNotifierProvider<StoriesNotifier, List<StoryModel>>(
  (ref) => StoriesNotifier(),
);

class StoriesNotifier extends StateNotifier<List<StoryModel>> {
  StoriesNotifier() : super([]);
  void upsert(StoryModel story) {
    final idx = state.indexWhere((s) => s.id == story.id);
    if (idx >= 0) {
      state[idx] = story;
      state = [...state];
    } else {
      state = [...state, story];
    }
  }
}

// Story Viewers
final storyViewersProvider =
    StateNotifierProvider<StoryViewersNotifier, List<StoryViewerModel>>(
  (ref) => StoryViewersNotifier(),
);

class StoryViewersNotifier extends StateNotifier<List<StoryViewerModel>> {
  StoryViewersNotifier() : super([]);
  void add(StoryViewerModel viewer) => state = [...state, viewer];

  void addOrUpdate(StoryViewerModel viewer) {
    final idx = state.indexWhere((v) => v.id == viewer.id);
    if (idx >= 0) {
      state[idx] = viewer;
      state = [...state];
    } else {
      state = [...state, viewer];
    }
  }
}

// Presence
final presenceProvider =
    StateNotifierProvider<PresenceNotifier, Map<String, PresenceModel>>(
  (ref) => PresenceNotifier(),
);

class PresenceNotifier extends StateNotifier<Map<String, PresenceModel>> {
  PresenceNotifier() : super({});
  void updatePresence(String userId, PresenceModel presence) {
    state = {...state, userId: presence};
  }
}

// Conversations
final conversationsProvider =
    StateNotifierProvider<ConversationsNotifier, List<Conversation>>(
  (ref) => ConversationsNotifier(),
);

class ConversationsNotifier extends StateNotifier<List<Conversation>> {
  ConversationsNotifier() : super([]);
  void addOrUpdate(Conversation convo) {
    final idx = state.indexWhere((c) => c.id == convo.id);
    if (idx >= 0) {
      state[idx] = convo;
      state = [...state];
    } else {
      state = [...state, convo];
    }
  }
}

// Messages
final messagesProvider = StateNotifierProvider<MessagesNotifier, List<Message>>(
  (ref) => MessagesNotifier(),
);

class MessagesNotifier extends StateNotifier<List<Message>> {
  MessagesNotifier() : super([]);

  void addOrUpdate(Message msg) {
    final idx = state.indexWhere((m) => m.id == msg.id);
    if (idx >= 0) {
      state[idx] = msg;
      state = [...state];
    } else {
      state = [...state, msg];
    }
  }

  void mergeAll(List<Message> newMsgs) {
    final existing = Map.fromEntries(state.map((m) => MapEntry(m.id, m)));
    for (final m in newMsgs) {
      existing[m.id] = m;
    }
    state = existing.values.toList()
      ..sort((a, b) => a.createdDateTime.compareTo(b.createdDateTime));
  }
}
