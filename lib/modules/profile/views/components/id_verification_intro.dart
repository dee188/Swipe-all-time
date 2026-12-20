import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

class IdVerificationIntroView extends StatelessWidget {
  const IdVerificationIntroView({super.key});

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
          text: "Start",
          onClick: () {
            Get.toNamed(
              Routes.selectIdentityScreen,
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
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Image.asset(
            AppImage.idVerification,
            height: 223,
            width: 223,
          ),
          addVerticalSpacing(AppSpacing.xLarge),
          CustomText(
            text: "ID verification",
            size: 38,
            weight: FontWeight.w600,
            fontFamily: "Lato",
          ),
          addVerticalSpacing(AppSpacing.xSmall),
          CustomText(
            text: "Take a photo of the front of your identity card",
            size: 16,
            fontFamily: "Lato",
            color: context.textGreyColor,
          ),
        ]),
      ),
    );
  }
}
