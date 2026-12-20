import 'dart:convert';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/home/data/model/home_feed_model.dart';
import 'package:swipe/modules/home/data/state/home_state.dart';
import 'package:swipe/modules/home/data/view_model/dummy_users.dart';
import 'package:swipe/modules/home/data/view_model/home_view_model.dart';
import 'package:swipe/modules/home/views/home/widget/swipeable_card.dart';
import 'package:swipe/modules/home/views/home/widget/user_homefeed_details_box.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/like_provider.dart';
import 'package:swipe/modules/profile/model/basic_info_model.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';

class HomeFeedBox extends ConsumerStatefulWidget {
  final HomeFeedProfileInfo matchInfo;
  final HomeFeedProfileInfo? nextMatchInfo;

  const HomeFeedBox({
    super.key,
    required this.matchInfo,
    this.nextMatchInfo,
  });

  @override
  ConsumerState<HomeFeedBox> createState() => _HomeFeedBoxState();
}

class _HomeFeedBoxState extends ConsumerState<HomeFeedBox> {
  static const _cardRadius = 20.0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      // Keeps your “people who liked you” analysis flow
      ref.read(likeProvider.notifier).analysisList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(homeFeedProvider);
    final notifier = ref.read(homeFeedProvider.notifier);
    final accountInfo = ref.watch(insightViewModelProvider);
    final basicInfo = accountInfo.profileStats?.data;

    final isLoading = state.isLoadingHomeFeed;

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: () => notifier.fetchMyFeed(),
      child: Skeletonizer(
        enabled: isLoading,
        child: Column(
          children: [
            addVerticalSpacing(AppSpacing.small),
            _buildProfileCards(
              state,
              notifier,
              widget.matchInfo,
              basicInfo,
            ),
            addVerticalSpacing(AppSpacing.large),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
              ),
              child: UserHomeFeedDetailsBox(
                matchInfo: state.myMatches?.isNotEmpty == true
                    ? state.myMatches!.first
                    : widget.matchInfo,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCards(
    HomeFeedState state,
    HomeFeedViewModel notifier,
    HomeFeedProfileInfo matchInfo,
    BasicInfoData? basicInfo,
  ) {
    final profiles =
        state.isLoadingHomeFeed ? dummyProfileInfo : (state.myMatches ?? []);
    if (profiles.isEmpty) return const SizedBox.shrink();

    return Stack(
      children: List.generate(
        profiles.length,
        (index) {
          final reverseIndex = profiles.length - 1 - index;
          final profile = profiles[reverseIndex];

          // TOP CARD
          if (reverseIndex == 0) {
            final age = profile.metadata?.age ?? basicInfo;
            final name = _getFirstName(profile.metadata?.name);
            final city = profile.metadata?.city ?? "";
            final country = profile.metadata?.country ?? "";

            return Padding(
              padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(_cardRadius.r),
                    child: SwipeableCard(
                      key: Key(profile.metadata?.userId ?? "user_$index"),
                      // SwipeableCard is now a plain wrapper; we ignore onSwipeComplete.
                      onSwipeComplete: (isLiked) {
                        // No-op pathway kept only for API compatibility
                      },
                      child: _buildProfileCard(profile),
                    ),
                  ),

                  // Bottom overlay info + actions
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: EdgeInsets.all(AppSpacing.medium),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(_cardRadius.r),
                          bottomRight: Radius.circular(_cardRadius.r),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            context.blackColor.withValues(alpha: .55),
                            context.blackColor.withValues(alpha: .25),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Name + location
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CustomText(
                                  text: "$name ($age)",
                                  size: 26.sp,
                                  color: ThemeColors.textWhiteColor,
                                  weight: FontWeight.w800,
                                ),
                                addVerticalSpacing(4),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: context.deviceWidth * .60,
                                  ),
                                  child: CustomText(
                                    text: "$city, $country",
                                    color: context.whiteColor
                                        .withValues(alpha: .95),
                                    size: 14.5.sp,
                                    isItalic: true,
                                    weight: FontWeight.w500,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Actions (button-only like/dislike)
                          Row(
                            children: [
                              _swipeButton(
                                context: context,
                                iconPath: AppImage.xMarkIcon,
                                onTap: () {
                                  notifier.handleSwipe(profile, false);
                                },
                              ),
                              addHorizontalSpacing(12.w),
                              _swipeButton(
                                context: context,
                                useHeartIcon: true,
                                onTap: () {
                                  notifier.handleSwipe(profile, true);
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          } else {
            // BACKGROUND CARDS (use the actual profile!)
            return Positioned(
              top: 12.h,
              left: 12.w + Constants.pageHorizontalPadding,
              right: 12.w + Constants.pageHorizontalPadding,
              child: _buildProfileCard(profile),
            );
          }
        },
      ),
    );
  }

  Widget _buildProfileCard(HomeFeedProfileInfo? matchInfo) {
    if (matchInfo == null || matchInfo.metadata == null) {
      return const SizedBox.shrink();
    }

    List images = [];
    try {
      images = jsonDecode(matchInfo.metadata!.images ?? "[]");
    } catch (_) {
      images = [];
    }

    // ✅ Safely get the first valid fileId
    String imageUrl = "";
    if (images.isNotEmpty &&
        images.first is Map &&
        images.first["fileId"] != null) {
      imageUrl = HelperFunctions.getFileUrl(
        fileId: images.first["fileId"],
        bucketId: ApiConstants.profileBucketId,
      );
    }

    return Skeleton.shade(
      child: Container(
        height: (context.deviceHeight * 0.68).clamp(420.0, 720.0),
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.whiteColor,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: context.blackColor.withValues(alpha: .18),
              blurRadius: 18,
              spreadRadius: 2,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: SwipeImageWidget(
          imageUrl: imageUrl,
          fit: BoxFit.cover,
          usePlaceholder: true,
          width: double.infinity,
          height: (context.deviceHeight * 0.68).clamp(420.0, 720.0),
        ),
      ),
    );
  }

  Widget _swipeButton({
    required BuildContext context,
    String? iconPath,
    bool useHeartIcon = false,
    VoidCallback? onTap,
  }) {
    return _AnimatedSwipeButton(
      context: context,
      iconPath: iconPath,
      useHeartIcon: useHeartIcon,
      onTap: onTap,
    );
  }

  String _getFirstName(String? fullName) {
    if (fullName == null || fullName.trim().isEmpty) return "";
    return fullName.trim().split(" ").first;
  }
}

class _AnimatedSwipeButton extends StatefulWidget {
  final BuildContext context;
  final String? iconPath;
  final bool useHeartIcon;
  final VoidCallback? onTap;

  const _AnimatedSwipeButton({
    required this.context,
    this.iconPath,
    this.useHeartIcon = false,
    this.onTap,
  });

  @override
  State<_AnimatedSwipeButton> createState() => _AnimatedSwipeButtonState();
}

class _AnimatedSwipeButtonState extends State<_AnimatedSwipeButton>
    with SingleTickerProviderStateMixin {
  bool _tapped = false;
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();

    // The controller still runs from 0 → 1
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600), // longer for double pulse
    );

    // Keyframes for two bounces: 1 → 1.25 → 0.95 → 1.2 → 1.0
    _scaleAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.25), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.25, end: 0.95), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 0.95, end: 1.2), weight: 25),
      TweenSequenceItem(tween: Tween(begin: 1.2, end: 1.0), weight: 30),
    ]).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleTap() async {
    try {
      await _controller.forward(from: 0);
      HapticFeedback.lightImpact();
      if (widget.useHeartIcon) {
        setState(() => _tapped = true);
        await Future.delayed(const Duration(milliseconds: 400));
        if (mounted) setState(() => _tapped = false);
      }

      widget.onTap?.call();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.useHeartIcon
        ? AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            transitionBuilder: (child, anim) =>
                ScaleTransition(scale: anim, child: child),
            child: _tapped
                ? ThemedImage(
                    key: const ValueKey('heartFilled'),
                    lightImage: AppImage.heartIcon,
                    darkImage: AppImage.heartIcon,
                    height: 28.sp,
                  )
                : ThemedImage(
                    key: const ValueKey('heartOutline'),
                    lightImage: AppImage.likeIcon,
                    darkImage: AppImage.likeIcon,
                    height: 24.sp,
                  ),
          )
        : IconBuilder(
            iconPath: widget.iconPath!,
            size: 18.sp,
            color: widget.context.blackColor.withValues(alpha: .85),
          );

    return ClipRRect(
      borderRadius: BorderRadius.circular(100.r),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _handleTap,
              customBorder: const CircleBorder(),
              child: Container(
                height: 56.h,
                width: 56.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: .35),
                  border: Border.all(
                    width: 1.2.w,
                    color: Colors.white.withValues(alpha: .55),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .10),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
