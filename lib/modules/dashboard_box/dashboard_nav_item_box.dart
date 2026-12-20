import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

import 'dashboard_provider.dart';

class DashboardNavItemBox extends ConsumerWidget {
  final DashboardNav label;
  final String svgPath;
  final bool isSelected;
  const DashboardNavItemBox({
    super.key,
    required this.label,
    required this.svgPath,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref.read(dashboardProvider.notifier).navigateTo(
              label,
            );
      },
      child: Container(
        height: 40.h,
        padding: EdgeInsets.symmetric(horizontal: 12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? (context.isDarkMode
                  ? HexColor("#2C0348")
                  : context.secondaryColor)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset(
              svgPath,
              semanticsLabel: label.name,
              colorFilter: isSelected
                  ? ColorFilter.mode(
                      context.isDarkMode
                          ? context.secondaryColor
                          : HexColor("#4b164c"),
                      BlendMode.srcIn,
                    )
                  : null,
              height: 24.h,
            ),
            if (isSelected) ...[
              addHorizontalSpacing(2),
              CustomText(
                text: label.label,
                size: HelperFunctions.isTabletDevice(context) ? 10.sp : 12.sp,
                weight: FontWeight.w600,
                color: context.isDarkMode
                    ? context.secondaryColor
                    : context.violetColor,
                fontFamily: "Lato",
              ),
            ]
          ],
        ),
      ),
    );
  }
}
