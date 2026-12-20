import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/rich_text/rich_text_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class PreLaunchDialogBox extends StatelessWidget {
  final Function() onContinue;
  const PreLaunchDialogBox({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          "assets/images/bg.png",
          height: context.deviceHeight,
          width: context.deviceWidth,
          fit: BoxFit.cover,
        ),
        Container(
          height: context.deviceHeight,
          width: context.deviceWidth,
          decoration: BoxDecoration(
              // color: context.backgroundColor,
              ),
          child: Container(
            color: Colors.white.withValues(alpha: .1),
            padding: EdgeInsets.symmetric(
              horizontal: 30.w,
              vertical: 40.h,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  addVerticalSpacing(60),
                  CustomText(
                    text: "Why we need your permissions",
                    size: 20,
                    isCenter: true,
                    fontFamily: "Lato",
                    weight: FontWeight.w700,
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  CustomText(
                    text:
                        "To give you the best experience, we’ll ask for a few permissions:",
                    size: 15,
                    color: context.textBlackColor,
                  ),
                  addVerticalSpacing(30),
                  PreLaunchItemBox(
                    svgPath: "assets/svgs/location.svg",
                    title: "Location",
                    description:
                        "Required throughout the app to ensure secure logins, recommendations of local events, and potential matches.",
                  ),
                  addVerticalSpacing(20),
                  PreLaunchItemBox(
                    svgPath: "assets/svgs/camera.svg",
                    title: "Camera & Photos",
                    description:
                        "Required during onboarding for uploading profile photos, event photos and account verification.",
                  ),
                  addVerticalSpacing(20),
                  PreLaunchItemBox(
                    svgPath: "assets/svgs/mic1.svg",
                    title: "Microphone",
                    description:
                        "Required for voice notes and live interactions",
                  ),
                  addVerticalSpacing(20),
                  PreLaunchItemBox(
                    svgPath: "assets/svgs/notify.svg",
                    title: "Notification",
                    description:
                        "Allows you to receive real time updates from your messages, matches and events",
                  ),
                  addVerticalSpacing(20),
                  CustomText(
                    text:
                        "We respect your privacy and will only use these permissions for their intended purposes. 😊",
                    weight: FontWeight.w500,
                    size: 14.sp,
                    letterHeight: 1.2,
                  ),
                  addVerticalSpacing(context.deviceHeight * .04),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CustomText(
                      text:
                          "You can change this settings later in phone settings.",
                      weight: FontWeight.w500,
                      size: 15.sp,
                    ),
                  ),
                  addVerticalSpacing(40),
                  SwipeButton(
                    width: 200,
                    text: "Continue",
                    onClick: onContinue,
                  ),
                  addVerticalSpacing(70),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class PreLaunchItemBox extends StatelessWidget {
  final String svgPath, title, description;
  const PreLaunchItemBox({
    super.key,
    required this.svgPath,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        CircleAvatar(
          radius: 23,
          backgroundColor: Colors.black.withValues(alpha: .2),
          child: SvgPicture.asset(
            svgPath,
            height: 20.h,
            colorFilter: ColorFilter.mode(
              context.blackColor,
              BlendMode.srcIn,
            ),
          ),
        ),
        addHorizontalSpacing(8),
        Expanded(
          child: RichTextWidget(
            texts: [
              BaseText(
                text: "$title Access: ",
                style: GoogleFonts.lato(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: context.textBlackColor,
                ),
              ),
              BaseText(
                text: description,
                style: GoogleFonts.lato(
                  fontSize: 13.sp,
                  color: context.textBlackColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
