import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/chat/domain/chat_provider.dart';
import 'package:swipe/modules/home/data/view_model/home_view_model.dart';
import 'package:swipe/modules/home/data/model/my_likes.dart';
import 'package:swipe/modules/home/views/status_and_likes/widget/like_user_dialog.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

final likeProvider = StateNotifierProvider<LikeNotifier, LikeStates>((ref) {
  return LikeNotifier(ref);
});

class LikeNotifier extends StateNotifier<LikeStates> {
  final Ref ref;
  LikeNotifier(this.ref) : super(LikeStates()) {
    analysisList();
  }

  /// Analyze likes to show profiles in the Likes dialog
  Future<void> analysisList() async {
    final profileNotifier = ref.read(profileViewModelProvider.notifier);
    List<LikeInfo> myLikes = state.myLikes ?? [];
    final Map<String, ProfileDetailsInfo> userFillDetails = {};
    final context = ref.read(globalBuildContextProvider) ?? Get.context!;
    final userId = HiveStorage.userId;

    if (myLikes.isEmpty) return;

    final List<String> currentChatUsers =
        ref.read(genChatProvider.notifier).getMyChatUsers();

    log.d("::::This is the chat room $currentChatUsers");
    for (var like in myLikes) {
      if (like.action == "Like" &&
          !(currentChatUsers.contains(like.swiperUserId) ||
              currentChatUsers.contains(like.targetUserId))) {
        final bool response = await profileNotifier.fetchOtherProfile(
          userId: userId != like.targetUserId.toString()
              ? like.targetUserId.toString()
              : like.swiperUserId.toString(),
        );

        if (response) {
          userFillDetails.addAll({
            like.swiperUserId!:
                ref.read(profileViewModelProvider).customProfileDetails!,
          });
        }
      }
    }

    if (userFillDetails.isNotEmpty) {
      state = state.copyWith(userFullDetails: userFillDetails);
      Future.delayed(const Duration(seconds: 3), () {
        Future.microtask(() {
          if (context.mounted) {
            showCustomDialog(
              context,
              allowDismissal: false,
              child: LikesUserDialogBox(),
            );
          }
        });
      });
    }
  }

  /// Handle user liking directly from Likes Dialog
  Future<void> handleLike({required String action}) async {
    final int currentIndex = state.activeLikeIndex ?? 0;
    final int totalLikes = state.userFullDetails?.values.length ?? 0;
    final ProfileDetailsInfo swiper =
        state.userFullDetails!.values.elementAt(currentIndex);
    final LikeInfo likeInfo =
        state.myLikes!.firstWhere((item) => item.targetUserId == swiper.id);

    // ✅ Use MatchesViewModel to perform like action
    await ref.read(homeFeedProvider.notifier).likeUser(
          likedUserId: swiper.id!,
          action: action,
          feature: "interest",
          matchPercentage: likeInfo.percentage ?? 0.0,
        );

    // ✅ Proceed to next like or close dialog
    if (totalLikes - 1 == currentIndex) {
      Get.close(1);
    } else {
      state = state.copyWith(activeLikeIndex: currentIndex + 1);
    }
  }
}

class LikeStates {
  final bool? isLoading;
  final List<LikeInfo>? myLikes;
  final int? activeLikeIndex;
  final Map<String, ProfileDetailsInfo>? userFullDetails;

  LikeStates({
    this.isLoading,
    this.myLikes,
    this.userFullDetails,
    this.activeLikeIndex,
  });

  LikeStates copyWith({
    bool? isLoading,
    List<LikeInfo>? myLikes,
    Map<String, ProfileDetailsInfo>? userFullDetails,
    int? activeLikeIndex,
  }) {
    return LikeStates(
      isLoading: isLoading ?? this.isLoading,
      myLikes: myLikes ?? this.myLikes,
      userFullDetails: userFullDetails ?? this.userFullDetails,
      activeLikeIndex: activeLikeIndex ?? this.activeLikeIndex,
    );
  }
}
