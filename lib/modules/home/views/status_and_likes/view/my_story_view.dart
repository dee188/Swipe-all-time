import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/chat/domain/states/stories_state.dart';
import 'package:swipe/modules/home/data/model/my_story_res.dart';
import 'package:swipe/modules/home/views/status_and_likes/data/status_provider.dart';
import 'package:swipe/modules/home/views/status_and_likes/widget/my_story_item_box.dart';

class MyStoryView extends ConsumerWidget {
  const MyStoryView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final StoriesState storyState = ref.watch(statusProvider);
    final List<StoryInfo> myStories = storyState.myStories ?? [];
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        centerTitle: true,
        title: AppBarTitleText(label: "My Story"),
      ),
      floatingActionButton: GestureDetector(
        onTap: () {
          Get.toNamed(
            Routes.statusMainScreen,
          );
        },
        child: CircleAvatar(
          radius: 30.r,
          backgroundColor: context.secondaryColor,
          child: IconBuilder(
            iconPath: AppImage.addIcon,
            color: context.whiteColor,
          ),
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.only(
                  bottom: AppSpacing.large,
                  top: AppSpacing.small,
                ),
                itemBuilder: (cxt, index) {
                  final StoryInfo storyInfo = myStories[index];
                  return MyStoryItemBox(
                    storyInfo: storyInfo,
                  );
                },
                separatorBuilder: (_, __) => addVerticalSpacing(
                  AppSpacing.small,
                ),
                itemCount: myStories.length,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
