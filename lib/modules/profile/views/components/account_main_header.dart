import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/hex_color.dart';
import 'package:swipe/core/utils/responsive_helper.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';

enum AccountTab {
  myAccount("My account"),
  plans("Plans"),
  swipe("Swipe");

  final String label;
  const AccountTab(this.label);
}

class AccountMainHeader extends ConsumerWidget {
  const AccountMainHeader({super.key});

  static const List<AccountTab> tabs = [
    AccountTab.myAccount,
    AccountTab.plans,
    AccountTab.swipe,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileNotifierProvider);
    final notifier = ref.read(profileNotifierProvider.notifier);

    final activeTab = profile.activeAccountTab ?? AccountTab.myAccount;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;

        // Responsive sizing
        final containerHeight = ResponsiveHelper.isMobile(availableWidth)
            ? 50.h
            : ResponsiveHelper.getResponsiveHeight(
                MediaQuery.of(context).size.height,
                0.06,
                min: 50,
                max: 65,
              );

        final horizontalMargin = ResponsiveHelper.getResponsivePadding(
          availableWidth,
          multiplier: 1.0,
        );

        final borderRadius = ResponsiveHelper.getResponsiveBorderRadius(
          availableWidth,
          30,
        );

        final innerBorderRadius = ResponsiveHelper.getResponsiveBorderRadius(
          availableWidth,
          25,
        );

        return Container(
          height: containerHeight,
          margin: EdgeInsets.symmetric(horizontal: horizontalMargin),
          decoration: BoxDecoration(
            color: HexColor('#E8E8E8'),
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          child: Row(
            children: tabs.map((tab) {
              final isSelected = activeTab == tab;
              return Expanded(
                child: GestureDetector(
                  onTap: () =>
                      notifier.updateProfileState({"activeAccountTab": tab}),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color:
                          isSelected ? HexColor("#BC16F6") : Colors.transparent,
                      borderRadius: BorderRadius.circular(innerBorderRadius),
                    ),
                    child: CustomText(
                      text: tab.label,
                      size: ResponsiveHelper.getResponsiveFontSize(
                          availableWidth, 14),
                      weight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color:
                          isSelected ? context.whiteColor : context.blackColor,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
}
