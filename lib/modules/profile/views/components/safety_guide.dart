import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/rich_text/rich_text_exporter.dart';
import '../../../../core/widget/spacer.dart';

class SafetyGuideView extends StatelessWidget {
  const SafetyGuideView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: CustomText(
          text: "Safely Guideline",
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
                    letterSpacing: 0,
                    height: 1.4,
                  ),
                  texts: [
                    BaseText(
                      text:
                          "At Swipe, your safety is our top priority. We are committed to creating a secure and trustworthy environment for all users. Follow these safety guidelines to protect yourself while enjoying your dating experience.",
                    ),
                    BaseText(text: "\n\n"),
                    BaseText(
                      text: "General Safety Tips\n",
                      style: GoogleFonts.lato(
                          color: context.textBlackColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0,
                          height: 1.4),
                    ),
                    BaseText(
                      text:
                          "\nProtect your personal information. Do not share personal details such as your home address, phone number, workplace, or financial information with anyone you’ve just met. Be cautious about sharing personal information in your profile or in early conversations. Stay on the platform. Keep communications within the Swipe app until you are comfortable and have established trust with the other person. Be wary of anyone who quickly wants to move the conversation to other platforms or personal contact details. Verify profiles. Look for verified profiles and complete your own verification to build trust and authenticity. Be cautious if a profile seems too good to be true or has limited information and photos.",
                    ),
                    BaseText(text: "\n\n"),
                    BaseText(
                      text: "Online Interaction Safety\n",
                      style: GoogleFonts.lato(
                          color: context.textBlackColor,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0,
                          height: 1.4),
                    ),
                    BaseText(
                      text:
                          "Be cautious with photos. Avoid sharing intimate or inappropriate photos with anyone you’ve just met. Remember that once a photo is sent, you lose control over how it may be used. Recognize red flags. Be alert for inconsistent stories, evasive answers, or attempts to manipulate your emotions. Trust your instincts—if something feels off, it probably is. Report suspicious behavior. Report any suspicious or inappropriate behavior to Swipe through the app’s reporting feature. Block users who make you feel uncomfortable or violate the community guidelines.",
                    ),
                    BaseText(text: "\n\n"),
                    BaseText(
                      text: "Planning and Going on Dates\n",
                      style: GoogleFonts.lato(
                        color: context.textBlackColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.4,
                      ),
                    ),
                    BaseText(
                      text:
                          "Meet in public places. For your first few dates, always meet in a public, populated place such as a café, restaurant, or park. Avoid secluded areas and private homes for initial meetings. Inform a friend. Tell a friend or family member about your plans, including where you’re going and who you’re meeting. Share details of your date and check in with them during or after the date. Arrange your own transportation. Use your own transportation to and from the date to maintain control over your movement. Avoid getting into a car with someone you don’t know well. Stay sober. Keep a clear mind by limiting alcohol consumption. Being sober helps you stay alert and make better decisions. Never leave your drink unattended or accept drinks from strangers.",
                    ),
                    BaseText(text: "\n\n"),
                    BaseText(
                      text: "Post-Date Safety\n",
                      style: GoogleFonts.lato(
                        color: context.textBlackColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.4,
                      ),
                    ),
                    BaseText(
                      text:
                          "Evaluate your comfort level. After the date, evaluate how you feel about the person and whether you want to see them again. Do not feel pressured to continue contact if you are uncomfortable or uninterested.\nCommunicate boundaries. Be clear and assertive about your boundaries. Respect others’ boundaries as well. If someone does not respect your boundaries, reconsider continuing the relationship.",
                    ),
                    BaseText(text: "\n\n"),
                    BaseText(
                      text: "Digital Safety\n",
                      style: GoogleFonts.lato(
                        color: context.textBlackColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.4,
                      ),
                    ),
                    BaseText(
                      text:
                          "Secure your account. Use a strong, unique password for your Swipe account and enable two-factor authentication if available. Regularly update your password and monitor your account for any unusual activity.\nBe wary of scams. Be alert for any requests for money or financial assistance. Never send money to someone you haven’t met in person. Report any suspicious financial requests to Swipe immediately.\nProtect your privacy on social media. Be mindful of what you share on social media, as it can provide information to potential scammers. Adjust your privacy settings to limit what strangers can see on your social media profiles.",
                    ),
                    BaseText(text: "\n\n"),
                    BaseText(
                      text: "Responding to Negative Experiences\n",
                      style: GoogleFonts.lato(
                        color: context.textBlackColor,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0,
                        height: 1.4,
                      ),
                    ),
                    BaseText(
                      text:
                          "Block and report abusive users. Use the block and report features within Swipe to deal with users who harass or threaten you. Provide as much detail as possible when reporting incidents to help our team take appropriate action.\nSeek support. If you experience harassment or abuse, consider seeking support from friends, family, or professional services. Use resources and hotlines available for individuals experiencing abuse or harassment.\n\nBy following these safety guidelines, you can help ensure a secure and enjoyable experience on Swipe. Your safety is our priority, and we encourage you to reach out to our support team if you have any concerns or need assistance. Stay safe and happy swiping!",
                    ),
                  ]),
              addVerticalSpacing(50),
            ],
          ),
        ),
      ),
    );
  }
}
