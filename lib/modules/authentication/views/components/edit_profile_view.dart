import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/authentication/views/widgets/auth_profile_widget_exporter.dart';
import 'package:swipe/modules/authentication/views/widgets/preview_personal_info_box.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class ProfilePreviewView extends HookConsumerWidget {
  const ProfilePreviewView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileNotifier = ref.read(profileViewModelProvider.notifier);
    final authNotifier = ref.read(authViewModelProvider.notifier);
    final hasLoadedOnce = useState(false);

    useEffect(() {
      Future.microtask(() async {
        await profileNotifier.fetchProfile();
        await profileNotifier.fetchSettings();
        await authNotifier.fetchImages();
        await profileNotifier.fetchAudios();
        await authNotifier.fetchPrompts();
      });
      return null;
    }, []);

    final profileState = ref.watch(profileViewModelProvider);
    final isLoading =
        profileState.isFetchingProfile || profileState.isFetchingOtherProfile;
    final profileInfo = profileState.profileDetails;

    useEffect(() {
      if (!isLoading && !hasLoadedOnce.value) {
        hasLoadedOnce.value = true;
      }
      return null;
    }, [isLoading, profileInfo]);

    final enableShimmer = !hasLoadedOnce.value && isLoading;
    Future<void> refreshView() async {
      await profileNotifier.fetchProfile();
      await authNotifier.fetchImages();
      await authNotifier.fetchPrompts();
      await profileNotifier.fetchAudios();
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: SizedBox(
            height: 24.h,
            width: 24.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
        actions: [
          CustomTextButton(
            text: "Preview",
            textSize: 18.sp,
            weight: FontWeight.w700,
            color: context.blackColor,
            onClick: () => Get.toNamed(Routes.userDetailsScreen),
          ).paddingOnly(right: Constants.pageHorizontalPadding),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return RefreshIndicator(
            color: context.primaryColor,
            backgroundColor: context.whiteColor,
            onRefresh: refreshView,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.symmetric(
                    horizontal: Constants.pageHorizontalPadding,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      Skeletonizer(
                        enabled: enableShimmer,
                        child: Column(
                          children: [
                            ProfileCompletionInfoBox(
                              constraints: constraints,
                            ),
                            addVerticalSpacing(AppSpacing.medium),
                            const ImageSelectionBoxBuilder(
                              parentLabel: "profilePreview",
                            ),
                            const AudioCentricBoxBuilder(),
                            addVerticalSpacing(AppSpacing.large),
                            BioBuilderBox(
                              fromProfilePreview: false,
                              description:
                                  profileInfo?.bio ?? "Update your bio",
                            ),
                            addVerticalSpacing(AppSpacing.large),
                            const PreviewPersonalInfoSection(),
                            addVerticalSpacing(AppSpacing.large),
                            const PreviewInterestSectionBuilder(),
                            addVerticalSpacing(AppSpacing.large),
                          ],
                        ),
                      ),
                      // ✅ Prompts section now scrolls inside same scroll view
                      const ProfilePromptsBoxBuilder(),
                      addVerticalSpacing(AppSpacing.large),
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
