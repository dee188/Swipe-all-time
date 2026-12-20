import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../authentication/views/widgets/themed_image_render.dart';

class IdentityVerificationView extends StatelessWidget {
  const IdentityVerificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: SizedBox(
            height: 24.h,
            width: 24.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: EdgeInsets.only(
          left: Constants.pageHorizontalPadding,
          right: Constants.pageHorizontalPadding,
          bottom: AppSpacing.xLarge,
        ),
        child: SwipeButton(
          width: 200,
          text: "Take photo",
          onClick: () {
            Get.toNamed(
              Routes.verificationSnapScreen,
            );
          },
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          addVerticalSpacing(AppSpacing.large),
          CustomText(
            text: "Identity Verification",
            size: 38,
            weight: FontWeight.w700,
            fontFamily: "Lato",
          ),
          addVerticalSpacing(AppSpacing.small),
          CustomText(
            text: "Take a photo of your government issued ID with your name",
            color: context.textGreyColor,
          ),
          addVerticalSpacing(AppSpacing.xLarge),
          SizedBox(
            height: 304,
            child: Image.asset(
              AppImage.selectCard,
            ),
          ),
          addVerticalSpacing(AppSpacing.medium),
          TaskCheckRow(
            label: "Take the photo in a room with enough light",
          ),
          addVerticalSpacing(AppSpacing.medium),
          TaskCheckRow(
            label:
                "Select the highest photo quality on the device you use to take the photo",
          ),
          addVerticalSpacing(AppSpacing.medium),
          TaskCheckRow(
            label:
                "ID are clear on the photo — nothing on the ID can be covered or censored",
          ),
        ]),
      ),
    );
  }
}

class TaskCheckRow extends StatelessWidget {
  final String label;
  const TaskCheckRow({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      IconBuilder(
        iconPath: AppImage.taskCheckIcon,
      ),
      addHorizontalSpacing(AppSpacing.small),
      Expanded(
        child: CustomText(
          text: label,
        ),
      ),
    ]);
  }
}
