import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../../config/theme/app_theme.dart';
import '../../../../../core/image_handler/swipe_image_render.dart';
import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';

class StatusItemBox extends StatelessWidget {
  const StatusItemBox({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        GestureDetector(
          onTap: () {
            Get.toNamed(
              Routes.myStoryScreen,
              // Routes.statusMainScreen,
            );
          },
          child: CircleAvatar(
            radius: context.isSmallDevice ? 25 : 35.33,
            backgroundColor: context.greyColor,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: SwipeImageWidget(
                imageUrl: HelperFunctions.getRandomImageUrl(),
                height: context.isSmallDevice ? 50 : 60.57,
                width: context.isSmallDevice ? 50 : 60.57,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        addVerticalSpacing(12),
        CustomText(
          text: "Your Story",
          size: 13,
          weight: FontWeight.w600,
        )
      ]),
      Positioned(
        bottom: 34,
        right: 5,
        child: CircleAvatar(
          radius: context.isSmallDevice ? 9 : 10.5,
          backgroundColor: context.whiteColor,
          child: CircleAvatar(
            radius: context.isSmallDevice ? 7 : 8.6,
            backgroundColor: ThemeColors.redColor,
            child: Icon(
              Icons.add,
              color: context.whiteColor,
              size: context.isSmallDevice ? 12 : 15,
            ),
          ),
        ),
      )
    ]);
  }
}
