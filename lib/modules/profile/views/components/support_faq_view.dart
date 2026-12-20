import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import 'account_widgets_exporter.dart';
import '../widgets/help_widget_exporter.dart';

class SupportFAQView extends StatelessWidget {
  const SupportFAQView({super.key});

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
                      if (topic == "Security" ||
                          topic.toLowerCase() == "payment settings" ||
                          topic.toLowerCase() == "premium subscription")
                        AccountItemSessionBox(
                            backgroundColor: context.buttonTextColor,
                            children: [
                              FAQItemBox(
                                topic: topic.capitalize!,
                                description:
                                    "We expect at a day’s start is you, better and happier than yesterday. We have got you covered share your concern or check our frequently asked questions listed below. At Swipe we expect at a day’s start is you, better and happier than yesterday. We have got you covered share your concern.",
                              ),
                            ]),
                      if (topic == "Account management")
                        AccountItemSessionBox(
                            backgroundColor: context.buttonTextColor,
                            children: [
                              FAQItemBox(
                                topic: topic.capitalize!,
                                description:
                                    "We expect at a day’s start is you, better and happier than yesterday. We have got you covered share your concern or check our frequently asked questions listed below. At Swipe we expect at a day’s start is you, better and happier than yesterday. We have got you covered share your concern.",
                              ),
                            ]),
                      if (topic == "Event") EventFaqBox(),
                      if (topic == "Matches") MatchesFaqBox(),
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
