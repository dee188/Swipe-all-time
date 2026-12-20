import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import 'account_widgets_exporter.dart';
import '../widgets/help_widget_exporter.dart';

class SupportView extends StatelessWidget {
  const SupportView({super.key});

  @override
  Widget build(BuildContext context) {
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
            height: 120,
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),
            // alignment: Alignment.centerLeft,
            color: context.isDarkMode
                ? context.secondaryColor
                : context.primaryColor,
            child: CustomText(
              text: "Hi there,\nhow can we help you",
              size: 38,
              letterSpacing: -1.4,
              letterHeight: 1.3,
              weight: FontWeight.w600,
              fontFamily: "Lato",
              color: context.whiteColor,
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
                      AccountItemSessionBox(
                          backgroundColor: context.buttonTextColor,
                          children: [
                            AccountItemBox(
                              svgPath: AppImage.privacyIcon,
                              label: "Security",
                              iconColor: context.blackColor,
                              avatarColor: context.isDarkMode
                                  ? context.secondaryColor.withValues(
                                      alpha: 0.4,
                                    )
                                  : null,
                              hideArrow: true,
                              onTapped: () {
                                Get.toNamed(
                                  Routes.supportFaqScreen,
                                  arguments: "Security",
                                );
                              },
                            ),
                            addVerticalSpacing(15),
                            AccountItemBox(
                              svgPath: AppImage.accountManagement,
                              label: "Account management",
                              avatarColor: context.isDarkMode
                                  ? context.secondaryColor.withValues(
                                      alpha: 0.4,
                                    )
                                  : null,
                              hideArrow: true,
                              iconColor: context.isDarkMode
                                  ? context.secondaryColor
                                  : null,
                              onTapped: () {
                                Get.toNamed(
                                  Routes.supportFaqScreen,
                                  arguments: "Account management",
                                );
                              },
                            ),
                            addVerticalSpacing(15),
                            AccountItemBox(
                              svgPath: AppImage.supportEvent,
                              label: "Event",
                              avatarColor: context.isDarkMode
                                  ? context.secondaryColor.withValues(
                                      alpha: 0.4,
                                    )
                                  : null,
                              hideArrow: true,
                              iconColor: context.isDarkMode
                                  ? context.secondaryColor
                                  : null,
                              onTapped: () {
                                Get.toNamed(
                                  Routes.supportFaqScreen,
                                  arguments: "Event",
                                );
                              },
                            ),
                            addVerticalSpacing(15),
                            AccountItemBox(
                              svgPath: AppImage.supportMatches,
                              label: "Matches",
                              avatarColor: context.isDarkMode
                                  ? context.secondaryColor.withValues(
                                      alpha: 0.4,
                                    )
                                  : null,
                              hideArrow: true,
                              iconColor: context.isDarkMode
                                  ? context.secondaryColor
                                  : null,
                              onTapped: () {
                                Get.toNamed(
                                  Routes.supportFaqScreen,
                                  arguments: "Matches",
                                );
                              },
                            ),
                            addVerticalSpacing(15),
                            AccountItemBox(
                              svgPath: AppImage.walletIcon,
                              label: "Payment settings",
                              avatarColor: context.isDarkMode
                                  ? context.secondaryColor.withValues(
                                      alpha: 0.4,
                                    )
                                  : null,
                              hideArrow: true,
                              iconColor: context.isDarkMode
                                  ? context.secondaryColor
                                  : null,
                              onTapped: () {
                                Get.toNamed(
                                  Routes.supportFaqScreen,
                                  arguments: "Payment settings",
                                );
                              },
                            ),
                            addVerticalSpacing(15),
                            AccountItemBox(
                              svgPath: AppImage.crownIcon,
                              label: "Premium subscription",
                              avatarColor: context.isDarkMode
                                  ? context.secondaryColor.withValues(
                                      alpha: 0.4,
                                    )
                                  : null,
                              hideArrow: true,
                              iconColor: context.isDarkMode
                                  ? context.secondaryColor
                                  : null,
                              onTapped: () {
                                Get.toNamed(
                                  Routes.supportFaqScreen,
                                  arguments: "Premium subscription",
                                );
                              },
                            ),
                          ]),
                      addVerticalSpacing(20),
                      NeedMoreHelpSection(),
                      addVerticalSpacing(50),
                    ]),
              ),
            ),
          )
        ]),
      ),
    );
  }
}
