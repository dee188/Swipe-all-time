import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/widget/custom_web_viewer.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/views/components/account_item_box.dart';

class AccountSwipeTabBox extends ConsumerWidget {
  const AccountSwipeTabBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          addVerticalSpacing(AppSpacing.large),

          // Help
          AccountItemBox(
            label: "Help",
            svgPath: AppImage.helpIcon,
            avatarColor: HexColor('#F3F3F3'),
            onTapped: () {
              Get.toNamed(Routes.supportScreen);
            },
          ),
          addVerticalSpacing(AppSpacing.small),

          // Crisis Support
          AccountItemBox(
            label: "Crisis Support",
            svgPath: AppImage.crisisSupportIcon,
            avatarColor: HexColor('#F3F3F3'),
            onTapped: () {
              Get.toNamed(Routes.crisisSupportScreen);
            },
          ),
          addVerticalSpacing(AppSpacing.small),

          // About Us
          AboutItemBox(
            label: "About Us",
            svgPath: AppImage.aboutUsIcon,
            avatarColor: HexColor('#F3F3F3'),
            onTapped: () => Get.to(
              () => WebViewScreen(
                url: "https://www.soulswipe.co.uk/",
                title: "About Us",
              ),
            ),
          ),
          addVerticalSpacing(AppSpacing.small),

          // Privacy Policy
          AccountItemBox(
            label: "Privacy Policy",
            svgPath: AppImage.privacyPolicyIcon,
            avatarColor: HexColor('#F3F3F3'),
            onTapped: () => Get.to(
              () => WebViewScreen(
                url: "https://www.soulswipe.co.uk/privacy.html",
                title: "Privacy Policy",
              ),
            ),
            // onTapped: () {
            // Get.toNamed(Routes.privacyPolicyScreen);
            // },
          ),
          addVerticalSpacing(AppSpacing.small),

          // Dating & Relationship Advice
          AccountItemBox(
            label: "Dating & relationship advice",
            svgPath: AppImage.relationshipAdviceIcon,
            avatarColor: HexColor('#F3F3F3'),
            onTapped: () {
              Get.toNamed(Routes.selfHelpLibraryPage);
            },
          ),
        ],
      ),
    );
  }
}
