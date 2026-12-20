import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/auth_view_model.dart';
import 'package:swipe/modules/chat/presentation/chat_main/view/chat_main_view.dart';
import 'package:swipe/modules/home/views/home/swipe_card_screen.dart';
import 'package:swipe/modules/matches/presentation/components/matches_main_view.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/components/account_main_view.dart';
import 'package:swipe/modules/profile/views/wellbeing/presentation/components/wellbeing_main_view.dart';

import 'dashboard_nav_item_box.dart';
import 'dashboard_provider.dart';

class DashboardNavHandler extends HookConsumerWidget {
  const DashboardNavHandler({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(profileViewModelProvider.notifier);
    final authState = ref.read(authViewModelProvider);
    final dashboardIndex = ref.watch(dashboardProvider);

    /// ✅ useEffect replaces initState
    useEffect(() {
      WidgetsBinding.instance.addObserver(_LifecycleObserver(ref));

      Future.microtask(() {
        if (authState.loginResponse?.data?.userId != null) {
          notifier.fetchProfile();
        }
        ref.read(globalBuildContextProvider.notifier).state = context;
      });

      return () {
        WidgetsBinding.instance.removeObserver(_LifecycleObserver(ref));
      };
    }, const []); // Runs once when widget is mounted

    final List<Widget> pages = const [
      HomeMainView(),
      MatchesMainView(),
      ChatMainView(),
      WellBeingScreen(
        backable: false,
        isTherapist: false,
      ),
      AccountMainView(),
    ];

    final safeIndex = (dashboardIndex >= 0 && dashboardIndex < pages.length)
        ? dashboardIndex
        : 0;

    return Scaffold(
      backgroundColor:
          safeIndex == 0 ? HexColor('#F5F6F7') : context.whiteColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(0),
        child: AppBar(
          backgroundColor:
              safeIndex == 0 ? HexColor('#F5F6F7') : context.backgroundColor,
          foregroundColor: context.blackColor,
        ),
      ),
      body: SafeArea(
        bottom: false,
        child: SizedBox(
          height: context.deviceHeight,
          width: context.deviceWidth,
          child: pages[safeIndex],
        ),
      ),
      bottomNavigationBar: Container(
        height: Platform.isIOS ? 95.h : 88.h,
        color: context.whiteColor,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  DashboardNavItemBox(
                    svgPath: AppImage.homeIcon,
                    label: DashboardNav.home,
                    isSelected: safeIndex == 0,
                  ),
                  DashboardNavItemBox(
                    svgPath: AppImage.matchesIcon,
                    label: DashboardNav.matches,
                    isSelected: safeIndex == 1,
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                ref
                    .read(dashboardProvider.notifier)
                    .navigateTo(DashboardNav.chat);
              },
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 30.r,
                    backgroundColor: safeIndex == 2
                        ? context.secondaryColor
                        : Colors.transparent,
                    child: CircleAvatar(
                      radius: 26.r,
                      backgroundColor: context.buttonColor,
                      child: SvgPicture.asset(
                        AppImage.chatIcon,
                        colorFilter: ColorFilter.mode(
                          context.whiteColor,
                          BlendMode.srcIn,
                        ),
                      ),
                    ),
                  ),
                  if (safeIndex == 2) ...[
                    addVerticalSpacing(2),
                    CustomText(
                      text: "Chat",
                      size: 12.sp,
                      weight: FontWeight.w600,
                      color: context.buttonColor,
                      fontFamily: "Lato",
                    ),
                  ],
                ],
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  DashboardNavItemBox(
                    svgPath: AppImage.goVentIcon,
                    label: DashboardNav.goVent,
                    isSelected: safeIndex == 3,
                  ),
                  DashboardNavItemBox(
                    svgPath: AppImage.accountIcon,
                    label: DashboardNav.profile,
                    isSelected: safeIndex == 4,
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

/// ✅ Custom LifecycleObserver to manage AppWrite subscriptions
class _LifecycleObserver with WidgetsBindingObserver {
  final WidgetRef ref;
  _LifecycleObserver(this.ref);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    log.d("The current AppLifecycleState: $state");
    switch (state) {
      case AppLifecycleState.paused:
        break;
      case AppLifecycleState.resumed:
        break;
      case AppLifecycleState.inactive:
        break;
      case AppLifecycleState.hidden:
        break;
      case AppLifecycleState.detached:
        break;
    }
  }
}
