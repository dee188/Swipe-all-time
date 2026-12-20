import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../widgets/help_widget_exporter.dart';

class HelpSupportView extends StatelessWidget {
  const HelpSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    bool isTablet = HelperFunctions.isTabletDevice(context);
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        backgroundColor:
            context.isDarkMode ? context.secondaryColor : context.primaryColor,
        foregroundColor: context.whiteColor,
      ),
      body: SizedBox(
        height: context.deviceHeight,
        width: context.deviceWidth,
        child: Column(children: [
          Container(
            height: HelperFunctions.isTabletDevice(context) ? 120.h : 140,
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),
            // alignment: Alignment.centerLeft,
            color: context.isDarkMode
                ? context.secondaryColor
                : context.primaryColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomText(
                  text: "Swipe Help Center",
                  size: isTablet ? 22 : 38,
                  letterSpacing: -1.4,
                  letterHeight: 1.3,
                  weight: FontWeight.w600,
                  fontFamily: "Lato",
                  color: context.whiteColor,
                ),
                SizedBox(
                  width: 300.w,
                  child: CustomText(
                    text:
                        "Welcome to the Swipe Help Center, where you can find answers to common questions and support for your experience on the app.",
                    letterHeight: 1.3,
                    size: isTablet ? 10 : 14,
                    weight: FontWeight.w500,
                    color: context.whiteColor,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
              ),
              child: SingleChildScrollView(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      addVerticalSpacing(20),
                      HelpCenterBox(
                        label: "Getting Started",
                        onTapped: () {
                          Get.toNamed(
                            Routes.helpSupportFaqScreen,
                            arguments: "Getting Started",
                          );
                        },
                      ),
                      addVerticalSpacing(AppSpacing.medium),
                      HelpCenterBox(
                        label: "Safety & Security",
                        onTapped: () {
                          Get.toNamed(
                            Routes.helpSupportFaqScreen,
                            arguments: "Safety & Security",
                          );
                        },
                      ),
                      addVerticalSpacing(AppSpacing.medium),
                      HelpCenterBox(
                        label: "Events & Goals",
                        onTapped: () {
                          Get.toNamed(
                            Routes.helpSupportFaqScreen,
                            arguments: "Events & Goals",
                          );
                        },
                      ),
                      addVerticalSpacing(AppSpacing.medium),
                      HelpCenterBox(
                        label: "Technical Support",
                        onTapped: () {
                          Get.toNamed(
                            Routes.helpSupportFaqScreen,
                            arguments: "Technical Support",
                          );
                        },
                      ),
                      addVerticalSpacing(AppSpacing.medium),
                      HelpCenterBox(
                        label: "Swipe Premium",
                        onTapped: () {
                          Get.toNamed(
                            Routes.helpSupportFaqScreen,
                            arguments: "Swipe Premium",
                          );
                        },
                      ),
                      addVerticalSpacing(AppSpacing.xLarge),
                      HelpCenterNeedMoreHelpSection(),
                      addVerticalSpacing(AppSpacing.xLarge),
                    ]),
              ),
            ),
          )
        ]),
      ),
    );
  }
}

class HelpCenterBox extends StatelessWidget {
  final String label;
  final Function()? onTapped;
  const HelpCenterBox({
    super.key,
    required this.label,
    this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    bool isTablet = HelperFunctions.isTabletDevice(context);
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      SwipeButton(
        width: 360.w,
        text: label,
        height: 43.h,
        textFamily: "Lato",
        color: context.whiteColor,
        textSize: isTablet ? 12 : 16,
        textFontWeight: FontWeight.w400,
        textColor: context.textBlackColor,
        onClick: onTapped,
      ),
    ]);
  }
}
