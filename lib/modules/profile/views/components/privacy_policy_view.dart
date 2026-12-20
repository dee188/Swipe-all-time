import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/constants/dummy_constants.dart';
import 'package:swipe/modules/profile/views/widgets/help_widget_exporter.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: CustomText(
          text: "Privacy Policy",
          color: context.blackColor,
          size: 20.sp,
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
                    letterSpacing: 0,
                    height: 1.4),
                texts: [
                  BaseText(
                    text:
                        "Welcome to Soul Swipe! Your privacy is important to us. This Privacy Policy outlines how we collect, use, disclose, and protect your personal information when you use our mobile dating application and related services (collectively, the \"Services\").",
                  ),
                ],
              ),
              ...privacySections.map(
                (section) => _buildPolicySection(
                  context,
                  section,
                ),
              ),
              addVerticalSpacing(50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPolicySection(BuildContext context, GuideSection section) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(30),
        GuideHeaderText(
          label: section.title,
        ),
        addVerticalSpacing(10),
        ...section.items.asMap().entries.map(
              (entry) => NumberingTextBox(
                index: int.parse(section.index[entry.key]),
                text: entry.value,
                hideIndex: section.index[entry.key] == "1000",
              ),
            ),
        if (section.title == "Contact Us")
          RichTextWidget(
            styleForAll: GoogleFonts.lato(
              color: context.textBlackColor,
              letterSpacing: 0,
              height: 1.4,
            ),
            texts: [
              BaseText(
                text: "Email: ",
              ),
              LinkText(
                text: "privacy@soulswipe.com",
                style: GoogleFonts.lato(
                  color: HexColor("#6D53F4"),
                  letterSpacing: 0,
                  height: 1.4,
                  decoration: TextDecoration.underline,
                ),
                onTapped: () {},
              ),
            ],
          ),
      ],
    );
  }
}
