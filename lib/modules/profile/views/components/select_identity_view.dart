import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../widgets/verification_widget_exporter.dart';

class SelectIdentityView extends StatelessWidget {
  const SelectIdentityView({super.key});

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
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          addVerticalSpacing(AppSpacing.large),
          CustomText(
            text: "Select identity type",
            size: 38,
            weight: FontWeight.w700,
            fontFamily: "Lato",
          ),
          addVerticalSpacing(AppSpacing.small),
          CustomText(
            text: "Lorem ipsum dolor sit amet, consectetur adipiscing elit ",
            color: context.textGreyColor,
          ),
          addVerticalSpacing(AppSpacing.xLarge),
          VerificationItemBox(
            svgPath: AppImage.cardUploadIcon,
            title: "International passport",
            subTitle:
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do ",
            onTapped: () {
              Get.toNamed(
                Routes.identityVerificationScreen,
              );
            },
          ),
          addVerticalSpacing(AppSpacing.medium),
          VerificationItemBox(
            svgPath: AppImage.cardUploadIcon,
            title: "Driver’s License",
            subTitle:
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do ",
          ),
          addVerticalSpacing(AppSpacing.medium),
          VerificationItemBox(
            svgPath: AppImage.cardUploadIcon,
            title: "National ID Card",
            subTitle:
                "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do ",
          ),
        ]),
      ),
    );
  }
}
