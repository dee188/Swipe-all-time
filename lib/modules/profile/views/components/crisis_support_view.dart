import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:url_launcher/url_launcher.dart';

class CrisisSupportView extends StatelessWidget {
  const CrisisSupportView({super.key});

  // ✅ Helper functions for actions
  Future<void> _callNumber(String number) async {
    final Uri phoneUri = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    } else {
      Get.snackbar(
        "Error",
        "Could not open phone dialer",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _sendEmail(String email) async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      query: Uri.encodeFull("subject=Crisis Support&body=Hi Samaritans, "),
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    } else {
      Get.snackbar(
        "Error",
        "Could not open email app",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _sendText(String message, String number) async {
    final Uri smsUri = Uri(scheme: 'sms', path: number, query: 'body=$message');
    if (await canLaunchUrl(smsUri)) {
      await launchUrl(smsUri);
    } else {
      Get.snackbar(
        "Error",
        "Could not open SMS app",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
    }
  }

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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Header
            Container(
              height: 80.h,
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: Constants.pageHorizontalPadding,
              ),
              color: context.isDarkMode
                  ? context.secondaryColor
                  : context.primaryColor,
              child: CustomText(
                text: "Crisis Support",
                size: 38.sp,
                letterSpacing: -1.4,
                letterHeight: 1.3,
                weight: FontWeight.w600,
                fontFamily: "Lato",
                color: context.whiteColor,
              ),
            ),

            // ✅ Body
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
                      CustomText(
                        text: "Free listening services",
                        size: 20.sp,
                        weight: FontWeight.w500,
                        color: HexColor("19001C"),
                      ),
                      addVerticalSpacing(10),
                      SizedBox(
                        width: 1.sw,
                        child: CustomText(
                          text:
                              "These services offer confidential support from trained volunteers. You can talk about anything that's troubling you, no matter how difficult:",
                          color: context.ashColor,
                        ),
                      ),
                      addVerticalSpacing(35),

                      // ✅ Call lines
                      CrisisItemBox(
                        title: "Call lines",
                        description: "Call 116 123 to talk to Samaritans",
                        icon: Icons.call,
                        onTap: () => _callNumber("116123"),
                      ),
                      addVerticalSpacing(15),

                      // ✅ Email support
                      CrisisItemBox(
                        title: "Email",
                        description:
                            "jo@samaritans.org for a reply within 24 hours",
                        icon: Icons.email_outlined,
                        onTap: () => _sendEmail("jo@samaritans.org"),
                      ),
                      addVerticalSpacing(15),

                      // ✅ Text support
                      CrisisItemBox(
                        title: "Short code",
                        description:
                            'Text "SHOUT" to 85258 to contact the Shout Crisis Text Line',
                        icon: Icons.sms_outlined,
                        onTap: () => _sendText("SHOUT", "85258"),
                      ),
                      addVerticalSpacing(40),

                      Center(
                        child: CustomText(
                          text:
                              "If you are in immediate danger, please call your local emergency number.",
                          size: 13.sp,
                          color: Colors.redAccent,
                          weight: FontWeight.w500,
                          isCenter: true,
                        ),
                      ),
                      addVerticalSpacing(20),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CrisisItemBox extends StatelessWidget {
  final String title;
  final String description;
  final IconData? icon;
  final VoidCallback? onTap;

  const CrisisItemBox({
    super.key,
    required this.title,
    required this.description,
    this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9.r),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: 1.sw * .2),
        padding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: 14.h,
        ),
        decoration: BoxDecoration(
          border: Border.all(
            width: 1.w,
            color: context.ashColor.withValues(alpha: .3),
          ),
          borderRadius: BorderRadius.circular(9.r),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null)
              Icon(
                icon,
                size: 24.sp,
                color: context.primaryColor,
              ),
            if (icon != null) SizedBox(width: 12.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: title,
                    size: 12.sp,
                    color: context.ashColor,
                  ),
                  addVerticalSpacing(8),
                  CustomText(
                    text: description,
                    weight: FontWeight.w500,
                    size: 16.sp,
                    color: Color(0xff32174C),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
