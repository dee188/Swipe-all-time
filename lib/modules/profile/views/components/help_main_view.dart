import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:swipe/config/route/app_router.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import 'account_widgets_exporter.dart';

class HelpMainView extends StatelessWidget {
  const HelpMainView({super.key});

  @override
  Widget build(BuildContext context) {
    final List<_HelpItem> helpItems = [
      _HelpItem(
        label: "Community Guidelines",
        svgPath: AppImage.warningIcon,
        onTapped: () {
          Get.toNamed(
            Routes.communityGuidelinesScreen,
          );
        },
      ),
      _HelpItem(
        label: "Help",
        svgPath: AppImage.helpIcon,
        onTapped: () {
          Get.toNamed(
            Routes.appHelpScreen,
          );
        },
      ),
      _HelpItem(
        label: "Safety Guidelines",
        svgPath: AppImage.warningIcon,
        onTapped: () {
          Get.toNamed(
            Routes.safetyGuidelinesScreen,
          );
        },
      ),
      _HelpItem(
        label: "Support",
        svgPath: AppImage.supportIcon,
        onTapped: () {
          Get.toNamed(
            Routes.helpSupportScreen,
          );
        },
      ),
      _HelpItem(
        label: "Relationship Assistant",
        svgPath: AppImage.relationAssistanceIcon,
        onTapped: () {},
      ),
    ];

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        backgroundColor: context.backgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Help Centre",
          style: TextStyle(
            color: context.blackColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            fontFamily: "Lato",
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: ListView.builder(
          padding: const EdgeInsets.only(top: 20),
          itemCount: helpItems.length,
          itemBuilder: (context, index) {
            final item = helpItems[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: AccountItemSessionBox(
                backgroundColor: context.buttonTextColor,
                height: 84,
                children: [
                  AccountItemBox(
                    label: item.label,
                    iconColor:
                        context.isDarkMode ? context.secondaryColor : null,
                    svgPath: item.svgPath,
                    onTapped: item.onTapped,
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HelpItem {
  final String label;
  final String svgPath;
  final VoidCallback onTapped;

  const _HelpItem({
    required this.label,
    required this.svgPath,
    required this.onTapped,
  });
}
