import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swipe/core/api_handler/endpoints.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/rich_text/rich_text_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../../cores/constants/dummy_constants.dart';
import '../widgets/help_widget_exporter.dart';

class AppHelpView extends StatelessWidget {
  const AppHelpView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: CustomText(
          text: "Help",
          color: context.blackColor,
          size: 20,
          weight: FontWeight.w600,
          fontFamily: "Lato",
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: SingleChildScrollView(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            addVerticalSpacing(10),
            RichTextWidget(
                styleForAll: GoogleFonts.lato(
                    color: context.textBlackColor,
                    letterSpacing: 0,
                    height: 1.4),
                texts: [
                  BaseText(
                    text:
                        "Welcome to Swipe! Whether you’re new to the app or need a refresher on its features, this detailed help guide will walk you through how to use Swipe effectively. Follow these steps to get started and make the most out of your dating experience.",
                  ),
                ]),
            addVerticalSpacing(15),
            ...helpSections.map((section) => _buildHelpSection(section)),
            addVerticalSpacing(10),
            _buildSupportContact(context),
            addVerticalSpacing(20),
            RichTextWidget(
                styleForAll: GoogleFonts.lato(
                  color: context.textBlackColor,
                  letterSpacing: 0,
                  height: 1.4,
                ),
                texts: [
                  BaseText(
                    text:
                        "By following this guide, you’ll be able to navigate and use Swipe effectively, enhancing your dating experience. If you have any questions or need further help, don’t hesitate to contact our support team. Happy swiping!",
                  ),
                ]),
            addVerticalSpacing(50),
          ]),
        ),
      ),
    );
  }

  Widget _buildHelpSection(GuideSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (section.majorTitle != null) ...[
          addVerticalSpacing(20),
          GuideHeaderText(
            label: section.majorTitle!,
            size: 17,
          ),
        ],
        addVerticalSpacing(10),
        GuideHeaderText(
          label: section.title,
          weight: FontWeight.w500,
        ),
        addVerticalSpacing(5),
        ...section.items.map((item) => NumberingTextBox(text: item)),
      ],
    );
  }

  Widget _buildSupportContact(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CustomText(
        text: "•",
        color: context.blackColor,
        letterSpacing: -.2,
        letterHeight: 1.3,
        fontFamily: "Sanchez",
      ),
      addHorizontalSpacing(5),
      Expanded(
        child: RichTextWidget(
            styleForAll: GoogleFonts.lato(
              color: context.textBlackColor,
              letterSpacing: 0,
              height: 1.4,
            ),
            texts: [
              BaseText(
                text:
                    "Contact Support: Reach out to our support team via email at ",
              ),
              LinkText(
                text: "${Endpoints.supportEmail}. ",
                style: GoogleFonts.lato(
                  color: HexColor("#6D53F4"),
                  letterSpacing: -.2,
                  decoration: TextDecoration.underline,
                ),
                onTapped: () {},
              ),
              BaseText(
                text: "for any assistance.",
              ),
            ]),
      ),
    ]);
  }
}
