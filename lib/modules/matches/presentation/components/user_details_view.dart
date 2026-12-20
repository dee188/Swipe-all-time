import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/home/views/home/widget/user_full_details_box.dart';
import 'package:swipe/modules/matches/presentation/widget/matches_widget_exporter.dart';
import 'package:swipe/modules/matches/view_model/match_view_model.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class UserDetailsView extends HookConsumerWidget {
  final String? userId;
  final String? imageUrl;
  const UserDetailsView({
    super.key,
    this.userId,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountInfo = ref.watch(insightViewModelProvider);
    final state = ref.watch(profileViewModelProvider);
    final notifier = ref.read(profileViewModelProvider.notifier);

    final isMe = (userId == null || userId == HiveStorage.userId.toString());
    final isLoadingOther = state.isFetchingOtherProfile;
    final basicInfo = accountInfo.profileStats?.data;

    // ✅ Extract fetched profile data
    final profileData = (state.userProfileModel?.data?.isNotEmpty ?? false)
        ? state.userProfileModel!.data!.first
        : null;

    // ✅ Match check
    final matchNotifier = ref.read(matchesViewModelProvider.notifier);
    final isMatched = matchNotifier.checkUser(
      userId: profileData?.id ?? userId ?? HiveStorage.userId.toString(),
    );

    useEffect(() {
      Future.microtask(() async {
        if (isMe) {
          await notifier.fetchProfile();
          await notifier.fetchPreferences();
        } else if (userId != null && userId!.isNotEmpty) {
          await notifier.fetchOtherProfile(userId: userId!);
          await ref
              .read(insightViewModelProvider.notifier)
              .fetchOtherProfileStats(userId: userId!);
        }
      });
      return null; // no cleanup needed
    }, [userId]);

    Future<void> refreshView() async {
      Future.microtask(() {
        if (isMe) {
          notifier.fetchProfile();
          notifier.fetchPreferences();
        } else if (userId != null) {
          notifier.fetchOtherProfile(userId: userId!);
          ref
              .read(insightViewModelProvider.notifier)
              .fetchOtherProfileStats(userId: userId!);
        }
      });
    }

    // Loading / unavailable states
    if (isLoadingOther || profileData == null) {
      return _loadingView(context, refreshView);
    }

    // ✅ Load preferences
    final preferenceModel = state.preferenceModel;
    final preferences = (preferenceModel?.data?.isNotEmpty ?? false)
        ? preferenceModel!.data!.first
        : null;

    // ✅ Extract display info
    final uiProfile = ref.watch(profileViewModelProvider).profileDetails ??
        ProfileDetailsInfo();

    final resolvedImageUrl = imageUrl ??
        basicInfo?.profileImg ??
        uiProfile.images?.firstOrNull ??
        "";

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        body: Stack(
          children: [
            SizedBox(
              height: context.deviceHeight,
              width: context.deviceWidth,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(
                  horizontal: Constants.pageHorizontalPadding,
                  vertical: AppSpacing.medium,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    addVerticalSpacing(1.sh * .1),

                    // 🖼️ Profile Image + Name
                    Stack(
                      children: [
                        resolvedImageUrl.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(30.r),
                                child: SwipeImageWidget(
                                  imageUrl: resolvedImageUrl,
                                  height: context.deviceHeight * .5,
                                  width: context.deviceWidth,
                                  fit: BoxFit.cover,
                                  usePlaceholder: true,
                                ),
                              )
                            : SizedBox(
                                height: 1.sh * .2.h,
                                child: Center(
                                  child: SvgPicture.asset(
                                    AppImage.imagePlaceHolder,
                                    height: 20.h,
                                  ),
                                ),
                              ),
                        const BlurEffectBox(),
                        UserNameInfoBox(
                          basicInfo: basicInfo,
                          profileInfo: uiProfile,
                          isMe: isMe,
                        ),
                      ],
                    ),

                    addVerticalSpacing(AppSpacing.medium),

                    // ✅ Prefilled user data box
                    UserFullDetailsBox(
                      profileInfo: profileData,
                      preferenceInfo: preferences,
                    ),
                  ],
                ),
              ),
            ),

            // 🔙 Top nav (match info)
            TopNavRow(isMatched: isMatched),
          ],
        ),
      ),
    );
  }

  Widget _loadingView(BuildContext context, Future<void> Function() refresh) {
    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refresh,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        body: Center(
          child: RotatingImageLoader(
            imagePath: AppImage.loader,
            size: 40.sp,
          ),
        ),
      ),
    );
  }
}
