import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';

class MyStoryItemBox extends ConsumerWidget {
  final StoryInfo storyInfo;
  const MyStoryItemBox({
    super.key,
    required this.storyInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(statusProvider.notifier).getStoryViewers(storyInfo);
        Get.toNamed(
          Routes.myStoryDetailsScreen,
        );
      },
      child: Container(
        height: 88,
        padding: EdgeInsets.symmetric(horizontal: 10),
        width: double.infinity,
        decoration: BoxDecoration(
          color: context.whiteColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  height: 40,
                  width: 40,
                  padding: EdgeInsets.all(1.4),
                  decoration: BoxDecoration(
                      color: context.whiteColor,
                      shape: BoxShape.circle,
                      border: Border.all(
                        width: 1.25,
                        color: context.secondaryColor,
                      )),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: SwipeImageWidget(
                      height: 35,
                      width: 35,
                      imageUrl: storyInfo.mediaurl,
                    ),
                  ),
                ),
                addHorizontalSpacing(AppSpacing.medium),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        if (storyInfo.viewCount == 0) return;
                        ref
                            .read(statusProvider.notifier)
                            .openViewersSheet(context, storyInfo);
                      },
                      child: CustomText(
                        text: "${storyInfo.viewCount ?? 0} views",
                        size: 16,
                        weight: FontWeight.w500,
                        fontFamily: "Lato",
                      ),
                    ),
                    CustomText(
                      text: HelperFunctions.formatTime(
                        storyInfo.createdAt!,
                      ),
                      color: context.ashColor,
                    ),
                  ],
                ),
              ],
            ),
            IconBuilder(
              iconPath: AppImage.deleteIcon,
              color: ThemeColors.redColor,
              onTapped: () {
                ref
                    .read(statusProvider.notifier)
                    .deleteStory(storyInfo.storyId!);
              },
            ),
          ],
        ),
      ),
    );
  }
}
