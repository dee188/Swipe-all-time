import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/modules/home/data/model/matched_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';

class LikesSection extends ConsumerWidget {
  final int totalLikesCount;
  final List<MatchStoryInfo> matchStory;

  const LikesSection({
    super.key,
    required this.totalLikesCount,
    required this.matchStory,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ringColor = HexColor('#D1A8EE');

    if (matchStory.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 100.h,
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        scrollDirection: Axis.horizontal,
        itemCount: matchStory.length + 1,
        separatorBuilder: (_, __) => SizedBox(width: 14.w),
        itemBuilder: (context, index) {
          // FIRST: Add Chip
          if (index == 0) {
            return InkWell(
              onTap: () {
                // Optional: Open a "view all stories" screen if needed.
              },
              child: _LikesAddChip(
                ringColor: ringColor,
                count: totalLikesCount,
              ),
            );
          }

          final story = matchStory[index - 1];
          final author =
              (story.author?.isNotEmpty ?? false) ? story.author!.first : null;

          final name = author?.name ?? 'Swipe User';
          final profileImg = author?.profileImg ?? '';
          final viewCount = story.viewCount ?? 0;

          return InkWell(
            onTap: () {
              ref.read(statusProvider.notifier).updateStatus({
                "otherActiveStory": story,
              });
              ref.read(statusProvider.notifier).viewStory(story);

              Get.toNamed(Routes.otherStoryDetailsScreen);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: SwipeImageWidget(
                    imageUrl: profileImg,
                    height: context.isSmallDevice ? 55 : 64,
                    width: context.isSmallDevice ? 55 : 64,
                    fit: BoxFit.cover,
                  ),
                ),
                SizedBox(height: 6.h),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CustomText(
                      text: name,
                      size: 12.sp,
                      weight: FontWeight.w600,
                      color: context.blackColor,
                    ),
                    if (viewCount > 0) ...[
                      CustomText(
                        text: ", ",
                        size: 12.sp,
                        weight: FontWeight.w600,
                        color: context.blackColor,
                      ),
                      CustomText(
                        text: "$viewCount",
                        size: 12.sp,
                        weight: FontWeight.w600,
                        color: ringColor,
                      ),
                    ],
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LikesAddChip extends StatelessWidget {
  final Color ringColor;
  final int count;
  const _LikesAddChip({
    required this.ringColor,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 65.w,
          height: 65.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(width: 3.w, color: ringColor),
            color: Colors.white,
          ),
          child: Icon(Icons.add, color: ringColor, size: 28.sp),
        ),
        SizedBox(height: 6.h),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomText(
              text: "Likes ",
              size: 12.sp,
              weight: FontWeight.w600,
              color: context.blackColor,
            ),
            CustomText(
              text: "$count",
              size: 12.sp,
              weight: FontWeight.w600,
              color: ringColor,
            ),
          ],
        ),
      ],
    );
  }
}
