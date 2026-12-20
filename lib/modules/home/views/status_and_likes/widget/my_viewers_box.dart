import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/story_viewers.dart';

class MyViewersBox extends ConsumerWidget {
  final StoryInfo storyInfo;
  const MyViewersBox({super.key, required this.storyInfo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    double possibleHeight = storyInfo.viewCount! * 60;
    final storyState = ref.watch(statusProvider);
    final List<StoryViewersInfo> storyViewers =
        storyState.activeStoryViewers ?? [];

    return Container(
        constraints: BoxConstraints(
          maxHeight: possibleHeight > context.deviceHeight * 0.8
              ? context.deviceHeight * .8
              : possibleHeight,
        ),
        child: ListView.separated(
          shrinkWrap: true,
          itemBuilder: (cxt, index) {
            final StoryViewersInfo storyViewer = storyViewers[index];
            return ViewersItemBox(
              storyViewerInfo: storyViewer,
            );
          },
          separatorBuilder: (_, __) => addVerticalSpacing(10),
          itemCount: storyViewers.length,
        )

        // ViewersItemBox(),
        );
  }
}

class ViewersItemBox extends StatelessWidget {
  final StoryViewersInfo storyViewerInfo;
  const ViewersItemBox({
    super.key,
    required this.storyViewerInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 68,
      padding: EdgeInsets.symmetric(horizontal: 10),
      width: double.infinity,
      child: Row(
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
                imageUrl: storyViewerInfo.profileImg,
              ),
            ),
          ),
          addHorizontalSpacing(AppSpacing.medium),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CustomText(
                text: "${storyViewerInfo.fullName}",
                size: 16.sp,
                weight: FontWeight.w500,
                fontFamily: "Lato",
              ),
              CustomText(
                text: HelperFunctions.formatTime(
                  storyViewerInfo.createdAt!,
                ),
                color: context.ashColor,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget buildViewersTopLeft(BuildContext context, {required String count}) {
  return CustomText(
    text: "$count viewers",
    weight: FontWeight.w600,
    color: context.textBlackColor,
  );
}
