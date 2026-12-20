import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/responsive_helper.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';

class AccountItemBox extends StatelessWidget {
  final String label, svgPath;
  final Color? iconColor;
  final Color? avatarColor;
  final Color? labelColor;
  final Widget? trailing;
  final bool hideArrow;
  final Function() onTapped;

  const AccountItemBox({
    super.key,
    required this.label,
    required this.svgPath,
    this.iconColor,
    this.avatarColor,
    this.labelColor,
    this.trailing,
    this.hideArrow = false,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;

        // Responsive sizing
        final avatarRadius = ResponsiveHelper.isMobile(availableWidth)
            ? 24.r
            : 24 * (ResponsiveHelper.isTablet(availableWidth) ? 1.15 : 1.3);

        final iconHeight = ResponsiveHelper.isMobile(availableWidth)
            ? 20.h
            : 20 * (ResponsiveHelper.isTablet(availableWidth) ? 1.15 : 1.3);

        final iconSpacing =
            ResponsiveHelper.getResponsiveSpacing(availableWidth, 10);

        return GestureDetector(
          onTap: onTapped,
          child: Container(
            color: Colors.transparent,
            width: ResponsiveHelper.getResponsiveContainerWidth(
              availableWidth,
              mobileMax: 1.sw,
              tabletMax: 700,
              desktopMax: 900,
            ),
            padding: EdgeInsets.symmetric(
              // horizontal: 10.w,
              vertical: 5.h,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left: Icon + Label
                Row(
                  children: [
                    CircleAvatar(
                      radius: avatarRadius,
                      backgroundColor: avatarColor ?? context.iconBoxColor,
                      child: SvgPicture.asset(
                        svgPath,
                        semanticsLabel: label,
                        height: iconHeight,
                        colorFilter: iconColor != null
                            ? ColorFilter.mode(iconColor!, BlendMode.srcIn)
                            : null,
                      ),
                    ),
                    addHorizontalSpacing(iconSpacing),
                    CustomText(
                      text: label,
                      size: ResponsiveHelper.getResponsiveFontSize(
                          availableWidth, 16),
                      fontFamily: "Lato",
                      weight: FontWeight.w400,
                      color: labelColor ?? context.blackColor,
                    ),
                  ],
                ),

                // Right: Trailing Widget or Arrow
                if (!hideArrow)
                  trailing ??
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: context.textGreyColor,
                        size: ResponsiveHelper.getResponsiveFontSize(
                            availableWidth, 16),
                      )
                else if (trailing != null)
                  trailing!,
              ],
            ),
          ),
        );
      },
    );
  }
}

class AboutItemBox extends StatelessWidget {
  final String label, svgPath;
  final Color? iconColor;
  final Color? avatarColor;
  final Color? labelColor;
  final Widget? trailing;
  final bool hideArrow;
  final Function() onTapped;

  const AboutItemBox({
    super.key,
    required this.label,
    required this.svgPath,
    this.iconColor,
    this.avatarColor,
    this.labelColor,
    this.trailing,
    this.hideArrow = false,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth;

        // Responsive sizing
        final avatarRadius = ResponsiveHelper.isMobile(availableWidth)
            ? 24.r
            : 24 * (ResponsiveHelper.isTablet(availableWidth) ? 1.15 : 1.3);

        final iconHeight = ResponsiveHelper.isMobile(availableWidth)
            ? 30.h
            : 30 * (ResponsiveHelper.isTablet(availableWidth) ? 1.15 : 1.3);

        final iconSpacing =
            ResponsiveHelper.getResponsiveSpacing(availableWidth, 10);

        return GestureDetector(
          onTap: onTapped,
          child: Container(
            color: Colors.transparent,
            width: ResponsiveHelper.getResponsiveContainerWidth(
              availableWidth,
              mobileMax: 1.sw,
              tabletMax: 700,
              desktopMax: 900,
            ),
            padding: EdgeInsets.symmetric(
              vertical: 5.h,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Left: Icon + Label
                Row(
                  children: [
                    CircleAvatar(
                      radius: avatarRadius,
                      backgroundColor: avatarColor ?? context.iconBoxColor,
                      child: Image.asset(
                        svgPath,
                        height: iconHeight,
                      ),
                    ),
                    addHorizontalSpacing(iconSpacing),
                    CustomText(
                      text: label,
                      size: ResponsiveHelper.getResponsiveFontSize(
                          availableWidth, 16),
                      fontFamily: "Lato",
                      weight: FontWeight.w400,
                      color: labelColor ?? context.blackColor,
                    ),
                  ],
                ),

                // Right: Trailing Widget or Arrow
                if (!hideArrow)
                  trailing ??
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: context.textGreyColor,
                        size: ResponsiveHelper.getResponsiveFontSize(
                            availableWidth, 16),
                      )
                else if (trailing != null)
                  trailing!,
              ],
            ),
          ),
        );
      },
    );
  }
}
