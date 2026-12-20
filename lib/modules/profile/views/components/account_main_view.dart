import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shimmer/shimmer.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/responsive_helper.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/loading_widget.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/text_controllers.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/profile/model/basic_info_model.dart';
import 'package:swipe/modules/profile/model/chat_insight_model.dart';
import 'package:swipe/modules/profile/model/insight_enum.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

import 'account_widgets_exporter.dart';

class AccountMainView extends HookConsumerWidget {
  const AccountMainView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    _initializeControllers(ref, context);

    final profileProvider = ref.watch(profileNotifierProvider);
    final profileState = ref.watch(profileViewModelProvider);
    final imageFile = profileProvider.images?["profileImage"];
    final profileInfo = profileState.profileDetails;
    final bool isLoading = profileState.isFetchingProfile;

    // ✅ Watch insights
    final insightState = ref.watch(insightViewModelProvider);
    final BasicInfoData? profileStats = insightState.profileStats?.data;
    final ChatInsightModel? chatStats = insightState.chatStats;

    // Extract values safely
    final String reachCount = profileStats?.stats?.reaches?.toString() ?? "0";
    final String matchCount = profileStats?.stats?.matches?.toString() ?? "0";
    final String profileViewCount =
        chatStats?.data?.stats?.totalMatches?.toString() ?? "0";

    // Only block on the very first load (no cached profile yet)
    final bool hasProfile = profileInfo != null;
    final bool isInitialLoading = isLoading && !hasProfile;

    final notifier = ref.read(profileViewModelProvider.notifier);
    Future<void> refreshView() async {
      await notifier.fetchProfile();
      await notifier.fetchPlans();
      // ✅ Fetch insights when refreshing
      await ref.read(insightViewModelProvider.notifier).fetchProfileStats();
      await ref.read(insightViewModelProvider.notifier).fetchChatStats();
      await ref.read(insightViewModelProvider.notifier).fetchMatchStats();
    }

    // ---------- Initial blocking shimmer ----------
    if (isInitialLoading) {
      return LayoutBuilder(
        builder: (context, constraints) {
          return RefreshIndicator(
            color: context.primaryColor,
            backgroundColor: context.whiteColor,
            onRefresh: refreshView,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  addVerticalSpacing(AppSpacing.medium),
                  _buildSettingsRow(context, constraints.maxWidth),
                  addVerticalSpacing(AppSpacing.medium),
                  _buildShimmerEffect(context),
                  AccountMainHeader(),
                  AccountMainBodyBuilder(),
                ],
              ),
            ),
          );
        },
      );
    }

    // ---------- Main content (loads silently after first load) ----------
    return LayoutBuilder(
      builder: (context, constraints) {
        return RefreshIndicator(
          color: context.primaryColor,
          backgroundColor: context.whiteColor,
          onRefresh: refreshView,
          child: Stack(
            children: [
              SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    addVerticalSpacing(AppSpacing.medium),
                    _buildSettingsRow(context, constraints.maxWidth),
                    addVerticalSpacing(AppSpacing.medium),
                    Skeletonizer(
                      enabled: isLoading,
                      child: _buildProfileSection(
                        context,
                        ref,
                        imageFile,
                        profileStats,
                        reachCount,
                        matchCount,
                        profileViewCount,
                        constraints.maxWidth,
                      ),
                    ),
                    AccountMainHeader(),
                    AccountMainBodyBuilder(),
                  ],
                ),
              ),

              // Small, unobtrusive spinner while refreshing
              if (isLoading || insightState.isFetchingProfileStats)
                Positioned(
                  top: 8.h,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: SizedBox(
                      width: 18.h,
                      height: 18.h,
                      child: LoadingWidget(
                        color: context.primaryColor,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _initializeControllers(WidgetRef ref, BuildContext context) {
    useEffect(
      () {
        WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) {
          ref.read(globalBuildContextProvider.notifier).state = context;
          ref
              .read(textControllersProvider.notifier)
              .initializeTextController(["bio"]);

          // ✅ Fetch insights after first build
          final vm = ref.read(insightViewModelProvider.notifier);
          vm.fetchProfileStats();
          vm.fetchChatStats();
          vm.fetchMatchStats();
        });
        return null;
      },
      [],
    );
  }

  Widget _buildSettingsRow(BuildContext context, double availableWidth) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        CustomText(
          text: "Account",
          color: context.blackColor,
          weight: FontWeight.w700,
          size: ResponsiveHelper.getResponsiveFontSize(availableWidth, 24),
        ).paddingOnly(left: Constants.pageHorizontalPadding),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildSettingsIcon(
              context,
              AppImage.settingsIcon,
              Routes.settingsScreen,
            ),
            _buildSettingsIcon(
              context,
              AppImage.preferenceIcon,
              Routes.preferencesSettingsScreen,
            ),
          ],
        ).paddingSymmetric(horizontal: Constants.pageHorizontalPadding),
      ],
    );
  }

  Widget _buildSettingsIcon(
      BuildContext context, String iconPath, String route) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpacing.small),
      child: CircleAvatar(
        radius: 18,
        backgroundColor: context.secondaryColor.withValues(alpha: 0.7),
        child: Padding(
          padding: EdgeInsets.all(8.sp),
          child: IconBuilder(
            iconPath: iconPath,
            color: context.blackColor,
            size: 35.sp,
            onTapped: () => Get.toNamed(route),
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerEffect(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: context.borderColor.withValues(alpha: 0.3),
      highlightColor: context.whiteColor,
      child: Column(
        children: [
          const CircleAvatar(radius: 71),
          const SizedBox(height: 10),
          Container(height: 8, width: 200, color: Colors.green),
        ],
      ),
    );
  }

  Widget _buildProfileSection(
    BuildContext context,
    WidgetRef ref,
    XFile? imageFile,
    BasicInfoData? profileInfo,
    String reachCount,
    String matchCount,
    String profileViewCount,
    double availableWidth,
  ) {
    return Column(
      children: [
        _buildProfileAvatar(
          context,
          imageFile,
          profileInfo,
          reachCount,
          matchCount,
          profileViewCount,
          availableWidth,
        ),
        SizedBox(height: 30.h),
      ],
    );
  }

  Widget _buildProfileAvatar(
    BuildContext context,
    XFile? imageFile,
    BasicInfoData? profileInfo,
    String reachCount,
    String matchCount,
    String profileViewCount,
    double availableWidth,
  ) {
    final zodiac = ZodiacSign.fromString(profileInfo?.zodiacSign ?? "");
    final zodiacDisplay =
        zodiac != null ? "${zodiac.symbol} ${zodiac.name}" : "N/A";

    final dobReadable = (profileInfo?.dateOfBirth != null)
        ? "🍰 ${HelperFunctions.getMonthDayReadable(profileInfo!.dateOfBirth!.toIso8601String())}"
        : "DOB N/A";

    // Responsive sizing
    final cardPadding =
        ResponsiveHelper.getResponsivePadding(availableWidth, multiplier: 1.0);
    final cardMargin =
        ResponsiveHelper.getResponsivePadding(availableWidth, multiplier: 1.0);
    final cardBorderRadius =
        ResponsiveHelper.getResponsiveBorderRadius(availableWidth, 25);

    return Container(
      padding: EdgeInsets.all(cardPadding),
      margin: EdgeInsets.symmetric(horizontal: cardMargin),
      width: ResponsiveHelper.getResponsiveContainerWidth(
        availableWidth,
        mobileMax: 1.sw,
        tabletMax: 600,
        desktopMax: 700,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(cardBorderRadius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [HexColor("#BC16F6"), HexColor("#32174C")],
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              buildImageUpload(
                context,
                imageFile,
                profileInfo?.profileImg,
              ),
              SizedBox(width: 8.w),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: profileInfo?.name ?? "N/A",
                    color: context.whiteColor,
                    weight: FontWeight.w600,
                    size: ResponsiveHelper.getResponsiveFontSize(
                        availableWidth, 20),
                    letterSpacing: -.5,
                  ),
                  CustomText(
                    text: '@${profileInfo?.username ?? "N/A"}',
                    color: context.whiteColor,
                    weight: FontWeight.w400,
                    size: ResponsiveHelper.getResponsiveFontSize(
                        availableWidth, 14),
                    letterSpacing: -.5,
                  ),
                  SizedBox(height: 5.h),
                  Row(
                    children: [
                      buildDobAndZodiac(context, dobReadable, availableWidth),
                      SizedBox(width: 8.w),
                      buildDobAndZodiac(context, zodiacDisplay, availableWidth),
                    ],
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Container(
            width: ResponsiveHelper.isMobile(availableWidth)
                ? 1.sw
                : availableWidth * 0.9,
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
            decoration: BoxDecoration(
              color: context.whiteColor.withValues(alpha: .3),
              borderRadius: BorderRadius.circular(5.r),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                buildInsightRow(
                  context,
                  title: reachCount,
                  subtitle: 'Reach',
                  onTap: () => Get.toNamed(Routes.reachInsight),
                  availableWidth: availableWidth,
                ),
                Container(height: 50.h, width: 1.w, color: HexColor('#AAAAAA')),
                buildInsightRow(
                  context,
                  title: matchCount,
                  subtitle: 'Match',
                  onTap: () => Get.toNamed(Routes.matchedInsight),
                  availableWidth: availableWidth,
                ),
                // Container(height: 50.h, width: 1.w, color: HexColor('#AAAAAA')),
                // buildInsightRow(
                //   context,
                //   title: profileViewCount,
                //   subtitle: 'Profile view',
                //   onTap: () => Get.toNamed(Routes.reachInsight),
                //   availableWidth: availableWidth,
                // ),
              ],
            ),
          ),
          SizedBox(height: 5.h),
        ],
      ),
    );
  }

  Widget buildInsightRow(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    required double availableWidth,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          CustomText(
            text: title,
            color: context.whiteColor,
            weight: FontWeight.w600,
            size: ResponsiveHelper.getResponsiveFontSize(availableWidth, 20),
          ),
          CustomText(
            text: subtitle,
            color: context.whiteColor,
            weight: FontWeight.w400,
            size: ResponsiveHelper.getResponsiveFontSize(availableWidth, 12),
          ),
        ],
      ),
    );
  }

  Container buildDobAndZodiac(
      BuildContext context, String? text, double availableWidth) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border.all(width: 1.w, color: HexColor('#BC97D6')),
        borderRadius: BorderRadius.circular(
          ResponsiveHelper.getResponsiveBorderRadius(availableWidth, 20),
        ),
      ),
      child: CustomText(
        text: text ?? '',
        color: context.whiteColor,
        weight: FontWeight.w400,
        size: ResponsiveHelper.getResponsiveFontSize(availableWidth, 14),
        letterSpacing: -.5,
      ),
    );
  }

  Stack buildImageUpload(
      BuildContext context, XFile? imageFile, String? profileImage) {
    return Stack(
      clipBehavior: Clip.none,
      fit: StackFit.loose,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(width: 2.w, color: HexColor('#FFCEF7')),
            shape: BoxShape.circle,
          ),
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(width: 2.w, color: HexColor('#BC16F6')),
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 45.r,
              backgroundColor: context.greyColor,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(97.r),
                child: imageFile != null
                    ? Image.file(File(imageFile.path),
                        height: 97.h, width: 97.w, fit: BoxFit.cover)
                    : (profileImage != null && profileImage.isNotEmpty)
                        ? SwipeImageWidget(
                            imageUrl: profileImage,
                            allowFullScreen: true,
                            usePlaceholder: true,
                          )
                        : Center(
                            child: CustomText(
                              text: "Upload Image",
                              size: 13.sp,
                              weight: FontWeight.w500,
                              color: ThemeColors.blueColor,
                            ),
                          ),
              ),
            ),
          ),
        ),
        _buildVerificationBadge(context),
      ],
    );
  }

  Widget _buildVerificationBadge(BuildContext context) {
    return Positioned(
      bottom: 5.h,
      right: 1.w,
      child: GestureDetector(
        onTap: () => Get.toNamed(Routes.profilePreviewScreen),
        child: SvgPicture.asset(AppImage.uploadPhoto, height: 28.h),
      ),
    );
  }
}
