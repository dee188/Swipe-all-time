import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../authentication/domain/view_model/notifier/profile_provider.dart';
import '../components/account_widgets_exporter.dart';

class NeedMoreHelpSection extends ConsumerWidget {
  const NeedMoreHelpSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "Need more help?",
          size: 16,
          color: context.blackColor,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(10),
        AccountItemSessionBox(
          backgroundColor: context.buttonTextColor,
          children: [
            AccountItemBox(
              svgPath: AppImage.chatWithUs,
              label: "Chat with us",
              iconColor: context.blackColor,
              avatarColor: context.isDarkMode
                  ? context.secondaryColor.withValues(alpha: .4)
                  : null,
              hideArrow: true,
              onTapped: () {},
            ),
          ],
        ),
        // addVerticalSpacing(10),
        // AccountItemSessionBox(
        //   backgroundColor: context.buttonTextColor,
        //   children: [
        //     AccountItemBox(
        //       svgPath: AppImage.chatBotIcon,
        //       label: "Dating & relationship advice",
        //       iconColor: context.blackColor,
        //       avatarColor: context.isDarkMode
        //           ? context.secondaryColor.withValues(alpha: .4)
        //           : null,
        //       hideArrow: true,
        //       onTapped: () {
        //         Get.toNamed(Routes.selfHelpLibraryPage);
        //       },
        //     ),
        //   ],
        // ),
        // addVerticalSpacing(10),
        AccountItemSessionBox(
          backgroundColor: context.buttonTextColor,
          children: [
            AccountItemBox(
              svgPath: AppImage.chatBotIcon,
              label: "Contact us",
              avatarColor: context.isDarkMode
                  ? context.secondaryColor.withValues(alpha: .4)
                  : null,
              iconColor: context.blackColor,
              hideArrow: true,
              onTapped: () {
                ref.read(profileNotifierProvider.notifier).openContactUsSheet();
              },
            ),
          ],
        ),
      ],
    );
  }
}
