import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/rotating_image_loader.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/home/data/view_model/home_view_model.dart';
import 'package:swipe/modules/home/views/notification/domain/view_model/notification_view_model.dart';

class HomeTopActions extends ConsumerWidget {
  final bool showReload;
  final bool isReloading;
  final bool showMagicAi;
  final bool showPreference;
  final VoidCallback? onReload;

  const HomeTopActions({
    super.key,
    this.showPreference = true,
    this.showReload = true,
    this.isReloading = false,
    this.showMagicAi = true,
    this.onReload,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTablet = HelperFunctions.isTabletDevice(context);

    final notifState = ref.watch(notificationViewModelProvider);
    final unreadCount = notifState.notifications?.documents
            ?.where((n) => (n.status ?? '').toLowerCase() == 'unread')
            .length ??
        0;

    final showNotificationBadge = unreadCount > 0;

    // sizes tuned to the screenshot
    final leftCircleSize = isTablet ? 60.w : 50.w; // big pale circle
    final rightPillSize = isTablet ? 50.w : 45.w; // small right bubbles
    final rightIconSize = isTablet ? 26.w : 22.w;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // LEFT — big outlined circle with reload
        if (showReload)
          _OutlinedCircleButton(
            size: leftCircleSize,
            onTap: isReloading
                ? null
                : (onReload ??
                    () => ref.read(homeFeedProvider.notifier).resetFeed()),
            child: isReloading
                ? RotatingImageLoader(
                    imagePath: AppImage.reloadIcon,
                    size: rightIconSize,
                  )
                : _SvgIcon(
                    path: AppImage.reloadIcon,
                    color: context.textBlackColor,
                    size: rightIconSize,
                  ),
          )
        else
          SizedBox(width: leftCircleSize),

        // RIGHT — two white pills with soft purple glow
        Row(
          children: [
            if (showPreference) ...[
              _GlowPillButton(
                size: rightPillSize,
                iconSize: rightIconSize,
                svgPath: AppImage.prefIcon,
                onTap: () => Get.toNamed(Routes.preferencesSettingsScreen),
              ),
              addHorizontalSpacing(AppSpacing.medium),
            ],
            // if (showMagicAi) ...[
            //   _GlowPillButton(
            //     size: rightPillSize,
            //     iconSize: rightIconSize,
            //     svgPath: AppImage.magicAiIcon,
            //     onTap: () {},
            //   ),
            //   addHorizontalSpacing(AppSpacing.medium),
            // ],
            _BadgeWrapper(
              showBadge: showNotificationBadge,
              child: _GlowPillButton(
                size: rightPillSize,
                iconSize: rightIconSize,
                svgPath: AppImage.notificationIcon,
                onTap: () => Get.toNamed(Routes.notificationScreen),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Pale, large, outlined circle like the mock’s left control.
class _OutlinedCircleButton extends StatelessWidget {
  final double size;
  final Widget child;
  final VoidCallback? onTap;

  const _OutlinedCircleButton({
    required this.size,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ring = context.border2Color.withValues(alpha: .45);

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: size,
        width: size,
        decoration: BoxDecoration(
          color: context.whiteColor,
          shape: BoxShape.circle,
          border: Border.all(color: ring, width: .02.w),
        ),
        child: Center(
          child: Container(
            // subtle inner ring
            height: size - 6,
            width: size - 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: ring, width: 1.2),
            ),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}

/// Right-side white bubbles with soft purple glow (neumorphic feel).
class _GlowPillButton extends StatelessWidget {
  final String svgPath;
  final double size;
  final double iconSize;
  final VoidCallback? onTap;

  const _GlowPillButton({
    required this.svgPath,
    required this.size,
    required this.iconSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // soft purple glow like the screenshot
    final glow = [
      BoxShadow(
        color: const Color(0xFF6D53F4).withValues(alpha: .18),
        blurRadius: 20,
        spreadRadius: 1,
        offset: const Offset(0, 10),
      ),
      BoxShadow(
        color: const Color(0xFF6D53F4).withValues(alpha: .10),
        blurRadius: 12,
        spreadRadius: 0,
        offset: const Offset(0, 2),
      ),
    ];

    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: size,
        width: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.whiteColor,
          shape: BoxShape.circle,
          boxShadow: glow,
        ),
        child: _SvgIcon(
          path: svgPath,
          size: iconSize,
          color: context.textBlackColor,
        ),
      ),
    );
  }
}

/// Small badge that sits at the edge of the glow pill (top-right).
class _BadgeWrapper extends StatelessWidget {
  final bool showBadge;
  final Widget child;

  const _BadgeWrapper({required this.showBadge, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!showBadge) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          top: -2, // slightly outside
          right: -2,
          child: Container(
            width: 14.w,
            height: 14.w,
            decoration: BoxDecoration(
              color: ThemeColors.redColor,
              shape: BoxShape.circle,
            ),
          ),
        ),
      ],
    );
  }
}

class _SvgIcon extends StatelessWidget {
  final String path;
  final Color color;
  final double size;

  const _SvgIcon({
    required this.path,
    required this.color,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      path,
      height: size,
      width: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    );
  }
}

class HomeTopNavItemBox extends StatelessWidget {
  final String svgPath;
  final Function()? onTapped;
  final double? size, iconSize;
  final Color? bgColor, iconColor;
  const HomeTopNavItemBox({
    super.key,
    required this.svgPath,
    this.onTapped,
    this.size,
    this.iconSize,
    this.bgColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        height: (size ?? 36).sp,
        width: (size ?? 36).sp,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(
            100,
          ),
          color: bgColor ?? context.whiteColor,
          boxShadow: [
            BoxShadow(
              color: context.blackColor.withValues(alpha: 0.15),
              spreadRadius: 3,
              blurRadius: 10,
            ),
          ],
        ),
        child: SvgPicture.asset(
          svgPath,
          height: (iconSize ?? 21.81).sp,
          colorFilter: ColorFilter.mode(
            iconColor ?? context.blackColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}

class HomePageActionItemBox extends StatelessWidget {
  final String svgPath;
  final Function()? onTapped;
  final double? size, iconSize;
  final Color? bgColor, iconColor;
  const HomePageActionItemBox({
    super.key,
    required this.svgPath,
    this.onTapped,
    this.size,
    this.iconSize,
    this.bgColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        height: (size ?? 36),
        width: (size ?? 36),
        alignment: Alignment.center,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
              100,
            ),
            color: bgColor ?? context.whiteColor,
            border: Border.all(
              width: 1.w,
              color: context.border2Color.withValues(alpha: .5),
            )),
        child: SvgPicture.asset(
          svgPath,
          height: (iconSize ?? 21.81).sp,
          colorFilter: ColorFilter.mode(
            iconColor ?? context.blackColor,
            BlendMode.srcIn,
          ),
        ),
      ),
    );
  }
}
