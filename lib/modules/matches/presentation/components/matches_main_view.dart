import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/src/extensions/widget_extensions.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/chat/domain/states/stories_state.dart';
import 'package:swipe/modules/chat/domain/stories_vm.dart';
import 'package:swipe/modules/home/data/model/matched_story_res.dart';
import 'package:swipe/modules/home/views/home/widget/home_view_actions_box.dart';
import 'package:swipe/modules/matches/models/match_response.dart';
import 'package:swipe/modules/matches/presentation/widget/empty_match_box.dart';
import 'package:swipe/modules/matches/presentation/widget/matches_builder.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';

class MatchesMainView extends HookConsumerWidget {
  const MatchesMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matchState = ref.watch(matchesViewModelProvider);
    final matchVm = ref.read(matchesViewModelProvider.notifier);
    final statusVm = ref.read(storiesViewModelProvider.notifier);
    final StoriesState statusState = ref.watch(storiesViewModelProvider);
    final List<MatchStoryInfo> matchedStory = statusState.matchedStory ?? [];

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        statusVm.getMatchedStories();
      });
      return null;
    }, []);

    Future<void> refresh() async {
      Future.microtask(() {
        matchVm.getMatches();
        statusVm.getMatchedStories();
      });
    }

    final List<MatchInfo> items = matchState.matchesResponse?.data?.items ?? [];
    final int totalCount =
        matchState.matchesResponse?.data?.pageInfo?.count ?? items.length;

    // 👇 show loader side effect
    if (matchState.isReportingUser) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        HelperFunctions.showPageLoader(context);
      });
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: "Matches",
                  color: context.blackColor,
                  size: HelperFunctions.isTabletDevice(context)
                      ? 18.sp
                      : context.isSmallDevice
                          ? 23.sp
                          : 28.sp,
                  fontFamily: "Lato",
                  weight: FontWeight.w700,
                ),
                const HomeTopActions(
                  showPreference: false,
                  showReload: false,
                ).paddingSymmetric(
                  horizontal: Constants.pageHorizontalPadding,
                ),
              ],
            ),
            addVerticalSpacing(AppSpacing.medium),
            if (items.isNotEmpty)
              RichTextWidget(
                styleForAll: GoogleFonts.lato(
                  color: context.blackColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 16.sp,
                ),
                texts: [
                  const BaseText(text: "Your Matches "),
                  BaseText(
                    text: " $totalCount ",
                    style: GoogleFonts.lato(
                      color: context.secondaryColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const BaseText(text: "💑🏾"),
                ],
              ),
            addVerticalSpacing(AppSpacing.large),
            if (items.isEmpty)
              SizedBox(
                height: .6.sh,
                width: 1.sw,
                child: const EmptyMatchBox(),
              )
            else
              MatchesBuilder(
                matchStory: matchedStory,
                matches: items,
                isStoryLoading: statusState.isFetchingMatched,
                isMatchesLoading: matchState.isFetchingMatches,
              ),
            addVerticalSpacing(60),
          ],
        ),
      ),
    );
  }
}
