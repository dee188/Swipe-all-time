import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/chat/domain/states/stories_state.dart';
import 'package:swipe/modules/chat/domain/stories_vm.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/matches/presentation/widget/matches_widget_exporter.dart';

class ChatTopRowBuilder extends HookConsumerWidget {
  const ChatTopRowBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusVm = ref.read(storiesViewModelProvider.notifier);
    final StoriesState statusState = ref.watch(storiesViewModelProvider);

    final List<StoryInfo> othersStatus = statusState.stories ?? [];
    final List<StoryInfo> myStatus = statusState.myStories ?? [];
    final isLoading = statusState.isFetchingMine;

    // ✅ Prevents crash while loading
    if (myStatus.isNotEmpty && (myStatus.first.user?.isNotEmpty ?? false)) {
      log.d("::::The status is loading ::: ${myStatus.first.user!.first.name}");
    } else {
      log.d("::::My status is currently empty or no users yet");
    }

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        statusVm.getMyStory();
      });
      return null;
    }, []);

    return Skeletonizer(
      enabled: isLoading,
      child: Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          height: 96.h,
          child: ListView.separated(
            itemCount: othersStatus.length + 1,
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),
            shrinkWrap: true,
            itemBuilder: (cxt, index) {
              final bool isMe = index == 0;
              return MatchesTopInfoBox(
                isMe: isMe,
                storyInfo: isMe
                    ? (myStatus.isEmpty ? StoryInfo() : myStatus.first)
                    : othersStatus[index - 1],
              );
            },
            separatorBuilder: (_, __) => addHorizontalSpacing(AppSpacing.large),
          ),
        ),
      ),
    );
  }
}
