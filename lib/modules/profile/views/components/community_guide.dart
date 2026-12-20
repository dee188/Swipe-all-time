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

class CommunityGuideView extends StatelessWidget {
  const CommunityGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: CustomText(
          text: "Community Guideline",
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(10),
              RichTextWidget(
                styleForAll: GoogleFonts.lato(
                  color: context.textBlackColor,
                  letterSpacing: -.2,
                  height: 1.4,
                ),
                texts: [
                  BaseText(
                    text:
                        "Welcome to Swipe! To maintain a positive and respectful environment for all users, we have established the following community guidelines. By using Swipe, you agree to abide by these rules to ensure a safe and enjoyable experience for everyone.",
                  ),
                ],
              ),
              addVerticalSpacing(15),
              ...guideSections.map((section) => _buildGuideSection(section)),
              addVerticalSpacing(10),
              RichTextWidget(
                styleForAll: GoogleFonts.lato(
                  color: context.textBlackColor,
                  letterSpacing: -.2,
                ),
                texts: [
                  BaseText(
                    text:
                        "By following these guidelines, you contribute to a safe, respectful, and enjoyable community on Swipe. Thank you for being a part of our community and helping us maintain a positive environment for everyone.",
                  ),
                  BaseText(
                    text: "\n\n",
                  ),
                  BaseText(
                    text:
                        "If you have any questions or need assistance, please contact our support team at ",
                  ),
                  LinkText(
                    text: "${Endpoints.supportEmail}.",
                    style: GoogleFonts.lato(
                      color: HexColor("#6D53F4"),
                      letterSpacing: -.2,
                      decoration: TextDecoration.underline,
                    ),
                    onTapped: () {},
                  ),
                ],
              ),
              addVerticalSpacing(50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuideSection(GuideSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(15),
        GuideHeaderText(label: section.title),
        addVerticalSpacing(10),
        ...section.items.asMap().entries.map((entry) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: NumberingTextBox(
                  index: int.parse(section.index[entry.key]),
                  text: entry.value),
            )),
      ],
    );
  }
}
