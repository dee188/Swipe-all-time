import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/loading_widget.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/home/data/model/home_feed_model.dart';
import 'package:swipe/modules/home/data/view_model/dummy_users.dart';
import 'package:swipe/modules/home/data/view_model/home_view_model.dart';
import 'package:swipe/modules/home/views/home/widget/home_feed_box.dart';
import 'package:swipe/modules/home/views/home/widget/home_view_actions_box.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class HomeMainView extends StatefulHookConsumerWidget {
  const HomeMainView({super.key});

  @override
  ConsumerState<HomeMainView> createState() => _HomeMainViewState();
}

class _HomeMainViewState extends ConsumerState<HomeMainView> {
  bool _hasLoadedOnce = false;
  List<HomeFeedProfileInfo> _lastProfiles = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.wait([
        ref.read(homeFeedProvider.notifier).fetchMyFeed(),
        ref.read(matchesViewModelProvider.notifier).getMatches(),
        ref.read(profileViewModelProvider.notifier).fetchProfile(),
      ]);
    });
  }

  @override
  Widget build(BuildContext context) {
    final homeFeedState = ref.watch(homeFeedProvider);

    final feedNotifier = ref.read(homeFeedProvider.notifier);
    final matchNotifier = ref.read(matchesViewModelProvider.notifier);
    final profileNotifier = ref.read(profileViewModelProvider.notifier);

    final bool isLoading = homeFeedState.isLoadingHomeFeed;
    final int currentIndex = homeFeedState.currentIndex;
    final List<HomeFeedProfileInfo> myMatches =
        homeFeedState.myMatches ?? const <HomeFeedProfileInfo>[];

    if (myMatches.isNotEmpty) {
      _lastProfiles = myMatches;
    }
    if (!_hasLoadedOnce && !isLoading) {
      _hasLoadedOnce = true;
    }

    final bool enableShimmer = !_hasLoadedOnce && isLoading;

    final int safeMaxIndex = myMatches.isNotEmpty ? myMatches.length - 1 : 0;
    final int clampedIndex =
        myMatches.isNotEmpty ? currentIndex.clamp(0, safeMaxIndex) : 0;

    final List<HomeFeedProfileInfo> visibleProfiles = myMatches.isNotEmpty
        ? myMatches.skip(clampedIndex).toList()
        : (_hasLoadedOnce && _lastProfiles.isNotEmpty
            ? _lastProfiles
                .skip((_lastProfiles.isNotEmpty
                    ? clampedIndex.clamp(0, _lastProfiles.length - 1)
                    : 0))
                .toList()
            : <HomeFeedProfileInfo>[]);

    Future<void> refreshView() async {
      await Future.wait([
        feedNotifier.fetchMyFeed(),
        matchNotifier.getMatches(),
        profileNotifier.fetchProfile(),
      ]);
    }

    // First-time block: shimmer
    if (enableShimmer) {
      final HomeFeedProfileInfo? skeletonPrimary =
          dummyProfileInfo.isNotEmpty ? dummyProfileInfo.first : null;
      final HomeFeedProfileInfo? skeletonNext =
          dummyProfileInfo.length > 1 ? dummyProfileInfo[1] : null;

      return Skeletonizer(
        child: SingleChildScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          child: HomeFeedBox(
            matchInfo: skeletonPrimary!,
            nextMatchInfo: skeletonNext,
          ),
        ),
      );
    }

    // No data to show: empty state (and maybe a tiny loader on top)
    if (visibleProfiles.isEmpty) {
      return RefreshIndicator(
        color: context.primaryColor,
        backgroundColor: HexColor('#F5F6F7'),
        onRefresh: refreshView,
        child: Stack(
          children: [
            ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              children: [
                SizedBox(height: context.deviceHeight * .3),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
//
                    children: [
                      CustomText(
                        text: 'No more profiles to show',
                        size: 15.sp,
                        isItalic: true,
                      ),
                      12.verticalSpace,
                      SwipeButton(
                        width: 200,
                        text: "Refresh",
                        loading: isLoading,
                        onClick: refreshView,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (isLoading)
              Positioned(
                top: 8.h,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox(
                    width: 20.h,
                    height: 20.h,
                    child: LoadingWidget(
                      color: context.primaryColor,
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    // Main content (safe: visibleProfiles is non-empty)
    final HomeFeedProfileInfo primary = visibleProfiles[0];
    final HomeFeedProfileInfo? next =
        visibleProfiles.length > 1 ? visibleProfiles[1] : null;

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: HexColor('#F5F6F7'),
      onRefresh: refreshView,
      child: Stack(
        children: [
          SizedBox(
            height: context.deviceHeight,
            width: context.deviceWidth,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  addVerticalSpacing(AppSpacing.small),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Constants.pageHorizontalPadding,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        CustomText(
                          text: "Explore",
                          color: context.blackColor,
                          size: HelperFunctions.isTabletDevice(context)
                              ? 18.sp
                              : 28.sp,
                          fontFamily: "Lato",
                          weight: FontWeight.w700,
                        ),
                      ],
                    ),
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  HomeTopActions(
                    showPreference: true,
                    showReload: true,
                    showMagicAi: false,
                  ).paddingSymmetric(
                    horizontal: Constants.pageHorizontalPadding,
                  ),
                  addVerticalSpacing(AppSpacing.large),
                  HomeFeedBox(
                    matchInfo: primary,
                    nextMatchInfo: next,
                  ),
                ],
              ),
            ),
          ),
          if (isLoading)
            Positioned(
              top: 8.h,
              left: 0,
              right: 0,
              child: Center(
                child: SizedBox(
                  width: 20.h,
                  height: 20.h,
                  child: LoadingWidget(
                    color: context.primaryColor,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget buildDislikeButton(
    WidgetRef ref,
    HomeFeedViewModel notifier,
    HomeFeedProfileInfo profileInfo,
  ) {
    return Positioned(
      bottom: 15.h,
      left: 15.h,
      child: GestureDetector(
        onTap: () => notifier.handleSwipe(profileInfo, false),
        child: Container(
          height: 50.h,
          width: 50.w,
          padding: EdgeInsets.all(20.sp),
          decoration: BoxDecoration(
            color: context.whiteColor,
            shape: BoxShape.circle,
            border: Border.all(
              width: 1.w,
              color: context.borderColor.withValues(alpha: .5),
            ),
          ),
          child: IconBuilder(
            iconPath: AppImage.xMarkIcon,
            size: 15.sp,
          ),
        ),
      ),
    );
  }
}
