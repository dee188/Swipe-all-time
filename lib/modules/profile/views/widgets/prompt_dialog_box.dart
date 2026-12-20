import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart'
    show Collections;
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart'
    show ThemedImage;

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

class PromptDialogBox extends ConsumerWidget {
  final Collections promptInfo;
  const PromptDialogBox({
    super.key,
    required this.promptInfo,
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
          Stack(children: [
            Container(
              padding: EdgeInsets.all(30),
              margin:
                  EdgeInsets.symmetric(horizontal: context.deviceWidth * .1),
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: context.whiteColor,
              ),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: "${promptInfo.promptQuestion}",
                      fontFamily: "Lato",
                      color: context.textBlackColor,
                      size: 16,
                      weight: FontWeight.w500,
                    ),
                    addVerticalSpacing(AppSpacing.small),
                    CustomText(
                      text: "${promptInfo.promptAnswer}",
                      fontFamily: "Lato",
                      color: context.blackColor,
                      size: 24,
                      weight: FontWeight.w700,
                    ),
                    addVerticalSpacing(AppSpacing.small),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ThemedImage(
                        lightImage: AppImage.doubleHeartBlackIcon,
                        darkImage: AppImage.doubleHeartWhiteIcon,
                        height: 24,
                        onTapped: () {
                          Get.close(1);
                          HelperFunctions.showImagePopup(
                              context, AppImage.like2Icon);
                        },
                      ),
                    ),
                  ]),
            ),
            // EssentialDetailsEventActionCard(onTapped: () {
            //   log.d("::: You tapped on me :::");
            //   Get.close(1);
            //   HelperFunctions.showImagePopup(context, AppImage.like2Icon);
            // }),
          ]),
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
          )
        ],
      ),
    );
  }
}
