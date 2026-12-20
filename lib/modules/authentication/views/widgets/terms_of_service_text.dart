import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/custom_web_viewer.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';

class TermsOfServiceBox extends StatelessWidget {
  final Color textColor;
  const TermsOfServiceBox({
    super.key,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.center,
      child: RichTextWidget(
        alignment: TextAlign.center,
        texts: [
          BaseText(
            text: "By signing up, you agree to our ",
            style: GoogleFonts.lato(
              fontSize: HelperFunctions.getItemSize(
                16.sp,
                4,
              ),
              fontWeight: FontWeight.w400,
              color: textColor,
            ),
          ),
          LinkText(
            text: "Terms and Conditions of Use ",
            style: GoogleFonts.lato(
              fontSize: HelperFunctions.getItemSize(
                16,
                4,
              ),
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
            onTapped: () => Get.to(
              () => WebViewScreen(
                url: "https://www.soulswipe.co.uk/terms.html",
                title: "Terms of Service",
              ),
            ),
          ),
          BaseText(
            text: "and our ",
            style: GoogleFonts.lato(
              fontSize: HelperFunctions.getItemSize(
                16,
                3,
              ),
              color: textColor,
              fontWeight: FontWeight.w400,
            ),
          ),
          LinkText(
            text: "Privacy Policy",
            style: GoogleFonts.lato(
              fontSize: HelperFunctions.getItemSize(
                16,
                3,
              ),
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
            onTapped: () => Get.to(
              () => WebViewScreen(
                url: "https://www.soulswipe.co.uk/privacy.html",
                title: "Privacy Policy",
              ),
            ),
          ),
        ],
      ),
    );
  }
}
