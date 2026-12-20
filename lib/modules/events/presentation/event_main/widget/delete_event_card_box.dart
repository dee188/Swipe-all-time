import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../config/theme/app_theme.dart';
import '../../../../../core/utils/assets_managment.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';
import '../../../../authentication/views/widgets/themed_image_render.dart';

class DeleteEventCardBox extends StatelessWidget {
  const DeleteEventCardBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      ThemedImage(
        lightImage: AppImage.exclamationWhiteIcon,
        darkImage: AppImage.exclamationBlackIcon,
        height: 124,
      ),
      addVerticalSpacing(AppSpacing.medium),
      CustomText(
        text: "Remove from schedule?",
        size: 24,
        weight: FontWeight.w700,
        color: context.blackColor,
        fontFamily: "Lato",
      ),
      addVerticalSpacing(AppSpacing.xSmall),
      SizedBox(
        width: 244,
        child: CustomText(
          text:
              "Are you sure you want to remove this event from your schedule?",
          color: context.ashColor,
          fontFamily: "Lato",
          isCenter: true,
        ),
      ),
      addVerticalSpacing(AppSpacing.xLarge),
      SwipeButton(
        width: 200,
        text: "Yes",
        onClick: () {},
      ),
      addVerticalSpacing(AppSpacing.large),
      CustomTextButton(
        text: "No",
        weight: FontWeight.w600,
        textSize: 16,
        color: context.blackColor,
        onClick: () {
          Get.back();
        },
      )
    ]));
  }
}
