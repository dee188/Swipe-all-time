import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../widgets/help_widget_exporter.dart';

class HelpSupportFAQView extends StatelessWidget {
  const HelpSupportFAQView({super.key});

  @override
  Widget build(BuildContext context) {
    String topic = Get.arguments ?? "";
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
            height: 70,
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),
            // alignment: Alignment.centerLeft,
            color: context.isDarkMode
                ? context.secondaryColor
                : context.primaryColor,
            child: CustomText(
              text: topic.capitalize!,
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
                      if (topic == "Getting Started") GetStartedFaqBox(),
                      if (topic == "Swipe Premium") SwipePremiumFaqBox(),
                      if (topic == "Safety & Security") SafetySecurityFaqBox(),
                      if (topic == "Events & Goals") EventGoalsFaqBox(),
                      if (topic == "Technical Support")
                        TechnicalSupportFaqBox(),
                      addVerticalSpacing(20),
                      HelpCenterNeedMoreHelpSection(),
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
