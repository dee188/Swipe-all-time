import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/endpoints.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class SwipeTermsOfServiceBox extends StatelessWidget {
  final Widget? attachment;
  const SwipeTermsOfServiceBox({
    super.key,
    this.attachment,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: 10.h,
          children: [
            addVerticalSpacing(AppSpacing.medium),
            CustomText(
              text: "Our terms of service",
              fontFamily: "Lato",
              letterSpacing: -1,
              weight: FontWeight.w700,
              color: context.blackColor,
              size: HelperFunctions.isTabletDevice(context)
                  ? 20
                  : HelperFunctions.getItemSize(
                      38,
                      14,
                    ),
            ),
            RichTextWidget(
              styleForAll: GoogleFonts.lato(
                color: context.ashColor,
                fontWeight: FontWeight.w400,
                height: 1.5,
                fontSize: 15,
              ),
              texts: [
                BaseText(
                  text:
                      "We're excited to have you here! By joining Swipe, you agree to our simple guidelines. You must be 18 or older to use the app. Please make sure your information is accurate and keep your account secure. We want everyone to have a safe and enjoyable experience, so please refrain from any illegal or harmful activities.",
                ),
                BaseText(
                  text:
                      "\n\nOur content is protected, and by sharing on Swipe, you allow us to use your posts. The app is provided \"as is\" without warranties, and we reserve the right to suspend or terminate accounts if necessary.",
                ),
                BaseText(
                  text:
                      "\n\nOur terms are governed by Your Country law, and we may update these terms with 30 days' notice for significant changes. By continuing to use Swipe, you accept these updates.If you have any questions, feel free to reach out at ",
                ),
                LinkText(
                  text: " ${Endpoints.supportEmail}. ",
                  style: GoogleFonts.lato(
                    color: HexColor("#6d53f4"),
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.underline,
                    height: 1.45,
                    fontSize: 15,
                  ),
                  onTapped: () {
                    HelperFunctions.sendMail(
                      to: Endpoints.supportEmail,
                      subject: "Swipe Help center Request",
                    );
                  },
                ),
                BaseText(
                  text: "Welcome to Swipe, and happy swiping! ",
                ),
              ],
            ),
            addVerticalSpacing(
              20,
            ),
            if (attachment != null) attachment!,
          ],
        ),
      ),
    );
  }
}
