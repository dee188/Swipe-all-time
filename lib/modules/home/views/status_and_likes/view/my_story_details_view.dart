import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';

class MyStoryDetailsView extends ConsumerWidget {
  const MyStoryDetailsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StoryInfo storyInfo = ref.read(statusProvider).activeStory!;
    final userId = HiveStorage.userId;
    final bool isMe = storyInfo.user?.first.id == userId;
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        title: GestureDetector(
          onTap: () {
            if (storyInfo.viewCount == 0) return;

            ref
                .read(statusProvider.notifier)
                .openViewersSheet(context, storyInfo);
          },
          child: AppBarTitleText(
              label:
                  isMe ? "${storyInfo.viewCount ?? 0} views" : "Status view"),
        ),
        actions: [
          if (isMe)
            IconBuilder(
              iconPath: AppImage.deleteIcon,
              color: ThemeColors.redColor,
              onTapped: () {
                ref
                    .read(statusProvider.notifier)
                    .deleteStory(storyInfo.storyId!);
              },
            ).paddingOnly(right: 16),
        ],
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10.r),
              child: SwipeImageWidget(
                width: context.deviceWidth,
                imageUrl: storyInfo.mediaurl!,
                height: 400,
                allowFullScreen: true,
              ),
            ),
            12.verticalSpace,
            if (storyInfo.caption != null && storyInfo.caption!.isNotEmpty) ...[
              12.verticalSpace,
              CustomText(
                text: "Caption",
                weight: FontWeight.w700,
                size: 18,
                fontFamily: "Lato",
              ),
              8.verticalSpace,
              CustomText(
                text: "${storyInfo.caption}",
                weight: FontWeight.w500,
                color: context.ashColor,
                isItalic: true,
              ),
              30.verticalSpace,
            ],
          ],
        ),
      ),
    );
  }
}
