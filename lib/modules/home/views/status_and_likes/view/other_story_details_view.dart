import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/modules/home/data/model/matched_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';

class OtherStoryDetailsView extends ConsumerWidget {
  const OtherStoryDetailsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MatchStoryInfo? storyInfo = ref.read(statusProvider).otherActiveStory;

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        title: AppBarTitleText(
          label: "${storyInfo?.viewCount ?? 0} views",
        ),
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
                height: 400,
                imageUrl: storyInfo?.mediaurl ?? '',
                allowFullScreen: true,
                fileType: ImageType.network,
              ),
            ),
            12.verticalSpace,
            if ((storyInfo?.caption?.isNotEmpty ?? false)) ...[
              CustomText(
                text: "Caption",
                weight: FontWeight.w700,
                size: 18,
                fontFamily: "Lato",
              ),
              8.verticalSpace,
              CustomText(
                text: storyInfo!.caption!,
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
