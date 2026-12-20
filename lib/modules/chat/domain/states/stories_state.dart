import 'dart:io';

import 'package:swipe/core/api_handler/api_handler_models.dart';
import 'package:swipe/modules/home/data/model/matched_story_res.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart'; // contains `StoryInfo`
import 'package:swipe/modules/home/data/model/post_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/story_viewers.dart';

class StoriesState {
  // ───────────────────── UI RELATED STATE ─────────────────────
  final String backgroundColor;
  final String? message;
  final File? imageFile;
  final String? statusType;
  final int activeBgColorIndex;
  final bool? isLoading;

  // ✅ Story lists now use `StoryInfo` from MyStoryRes
  final List<StoryInfo>? myStories;
  final List<StoryInfo>? stories;
  final List<MatchStoryInfo>? matchedStory;
  final List<StoryViewersInfo>? activeStoryViewers;
  final StoryInfo? activeStory;
  final MatchStoryInfo? otherActiveStory;

  // ───────────────────── API RELATED LOADERS ─────────────────────
  final bool isPosting;
  final bool isDeleting;
  final bool isFetchingMatched;
  final bool isFetchingViewers;
  final bool isViewing;
  final bool isFetchingMine;

  // ───────────────────── API RESPONSE MODELS ─────────────────────
  final ResponseModel? responseModel;
  final PostStoryRes? postStoryRes;
  final MyStoryRes? storyRes;
  final MatchStoryRes? matchedStoryRes;
  // Error
  final String? errorMessage;

  const StoriesState({
    // UI defaults
    this.backgroundColor = "#ffffff",
    this.message,
    this.activeBgColorIndex = 0,
    this.imageFile,
    this.statusType,
    this.isLoading,
    this.myStories,
    this.stories,
    this.matchedStory,
    this.activeStory,
    this.otherActiveStory,
    this.activeStoryViewers,

    // API loaders
    this.isPosting = false,
    this.isDeleting = false,
    this.isFetchingMatched = false,
    this.isFetchingViewers = false,
    this.isViewing = false,
    this.isFetchingMine = false,

    // API data
    this.responseModel,
    this.postStoryRes,
    this.storyRes,
    this.matchedStoryRes,

    // Error
    this.errorMessage,
  });

  StoriesState copyWith({
    // UI
    String? backgroundColor,
    String? message,
    int? activeBgColorIndex,
    String? statusType,
    File? imageFile,
    bool? isLoading,
    List<StoryInfo>? myStories,
    List<StoryInfo>? stories,
    List<MatchStoryInfo>? matchedStory,
    StoryInfo? activeStory,
    MatchStoryInfo? otherActiveStory,
    List<StoryViewersInfo>? activeStoryViewers,

    // Loaders
    bool? isPosting,
    bool? isDeleting,
    bool? isFetchingMatched,
    bool? isFetchingViewers,
    bool? isViewing,
    bool? isFetchingMine,

    // API models
    ResponseModel? responseModel,
    PostStoryRes? postStoryRes,
    MyStoryRes? storyRes,
    MatchStoryRes? matchedStoryRes,
    // Error
    String? errorMessage,
  }) {
    return StoriesState(
      // UI
      backgroundColor: backgroundColor ?? this.backgroundColor,
      message: message ?? this.message,
      activeBgColorIndex: activeBgColorIndex ?? this.activeBgColorIndex,
      statusType: statusType ?? this.statusType,
      imageFile: imageFile ?? this.imageFile,
      isLoading: isLoading ?? this.isLoading,
      myStories: myStories ?? this.myStories,
      stories: stories ?? this.stories,
      matchedStory: matchedStory ?? this.matchedStory,
      activeStory: activeStory ?? this.activeStory,
      otherActiveStory: otherActiveStory ?? this.otherActiveStory,
      activeStoryViewers: activeStoryViewers ?? this.activeStoryViewers,

      // Loader updates
      isPosting: isPosting ?? this.isPosting,
      isDeleting: isDeleting ?? this.isDeleting,
      isFetchingMatched: isFetchingMatched ?? this.isFetchingMatched,
      isFetchingViewers: isFetchingViewers ?? this.isFetchingViewers,
      isViewing: isViewing ?? this.isViewing,
      isFetchingMine: isFetchingMine ?? this.isFetchingMine,

      // Response updates
      responseModel: responseModel ?? this.responseModel,
      postStoryRes: postStoryRes ?? this.postStoryRes,
      storyRes: storyRes ?? this.storyRes,
      matchedStoryRes: matchedStoryRes ?? this.matchedStoryRes,

      // Error
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
