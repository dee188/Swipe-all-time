import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/app_colors.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/custom_web_viewer.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

class UserDetailsSocialBox extends StatelessWidget {
  final Socials socials;
  const UserDetailsSocialBox({super.key, required this.socials});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CustomText(
        text: "Socials ",
        color: context.textBlackColor,
        weight: FontWeight.w500,
        size: 15.sp,
      ),
      addVerticalSpacing(AppSpacing.small),
      Container(
        alignment: Alignment.center,
        width: double.infinity,
        height: 45.h,
        padding: EdgeInsets.symmetric(
          horizontal: 10.w,
          vertical: 15.h,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          color: context.whiteColor,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.start, children: [
          if (socials.facebook != null) ...[
            IconBuilder(
              iconPath: AppImage.facebook2Icon,
              color: ThemeColors.blueColor,
              onTapped: () {
                Get.to(
                  () => WebViewScreen(
                    url: socials.facebook!,
                    title: "Facebook",
                  ),
                );
              },
            ),
            addHorizontalSpacing(14),
          ],
          if (socials.instagram != null) ...[
            IconBuilder(
              iconPath: AppImage.instagramIcon,
              color: ThemeColors.redColor,
              size: 18,
              onTapped: () {
                Get.to(
                  () => WebViewScreen(
                    url: socials.instagram!,
                    title: "Instagram",
                  ),
                );
              },
            ),
            addHorizontalSpacing(14),
          ],
          if (socials.twitter != null)
            IconBuilder(
              iconPath: AppImage.xIcon,
              size: 18,
              onTapped: () {
                Get.to(
                  () => WebViewScreen(
                    url: socials.twitter!,
                    title: "X",
                  ),
                );
              },
            ),
        ]),
      ),
    ]);
  }
}
