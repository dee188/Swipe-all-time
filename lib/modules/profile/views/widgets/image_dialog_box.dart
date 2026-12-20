import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/matches/presentation/widget/essential_details_event_action_card.dart'
    show EssentialDetailsEventActionCard;
import 'package:swipe/cores/others/logger_service.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/image_handler/swipe_image_render.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

class ImageDialogBox extends ConsumerWidget {
  final String imageUrl;
  const ImageDialogBox({
    super.key,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: context.deviceHeight,
      width: context.deviceWidth,
      color: context.backgroundColor.withValues(alpha: .9),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SwipeImageWidget(
                  imageUrl: imageUrl,
                  height: context.deviceHeight * .45,
                  width: context.deviceWidth * .8,
                ),
              ),
              EssentialDetailsEventActionCard(
                onTapped: () {
                  log.d("::: You tapped on me :::");
                  Get.close(1);
                  HelperFunctions.showImagePopup(context, AppImage.like2Icon);
                },
              ),
            ],
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomLabelTextField(
            hintText: "Write a comment",
            radius: 8,
            fillColor: context.whiteColor,
          ).paddingSymmetric(horizontal: context.deviceWidth * .1),
          addVerticalSpacing(AppSpacing.medium),
          CustomTextButton(
            text: "Cancel",
            color: ThemeColors.redColor,
            weight: FontWeight.w700,
            textSize: 18,
            onClick: () {
              Get.back();
            },
          ),
        ],
      ),
    );
  }
}
