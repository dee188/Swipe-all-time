import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/utils/constants/constants.dart';
import 'package:swipe/core/utils/extensions.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';
import 'package:swipe/modules/events/data/model/dummy_data.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';
import 'package:swipe/modules/home/views/home/widget/home_view_actions_box.dart';

class TherapistEventMainView extends HookConsumerWidget {
  final bool showTitle;
  const TherapistEventMainView({super.key, this.showTitle = true});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(eventsViewModelProvider.notifier);
    final state = ref.watch(eventsViewModelProvider);

    final searchCtrl = useTextEditingController();

    final isLoading = state.isLoading;
    final allEvents = state.events?.documents ?? const [];

    /// ✅ Split events into Upcoming & Past based on today's date
    final now = DateTime.now();
    final upcomingEvents = allEvents
        .where((e) => e.date != null && e.date!.isAfter(now))
        .toList()
      ..sort((a, b) => a.date!.compareTo(b.date!));

    final pastEvents = allEvents
        .where((e) => e.date != null && e.date!.isBefore(now))
        .toList()
      ..sort((a, b) => b.date!.compareTo(a.date!)); // most recent first
    useEffect(() {
      Future.microtask(() => notifier.fetchEvents());
      return null;
    }, const []);

    Future<void> refreshView() async {
      await notifier.fetchEvents(
        query: searchCtrl.text.trim().isEmpty ? null : searchCtrl.text.trim(),
      );
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: Stack(
        children: [
          SizedBox(
            height: context.deviceHeight,
            width: context.deviceWidth,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ────────── HEADER ──────────
                  Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (showTitle)
                            CustomText(
                              text: "Events",
                              color: context.blackColor,
                              size: HelperFunctions.isTabletDevice(context)
                                  ? 18
                                  : 28,
                              fontFamily: "Lato",
                              weight: FontWeight.w700,
                            ),
                        ],
                      ),
                      addVerticalSpacing(
                        HelperFunctions.isTabletDevice(context)
                            ? 0
                            : AppSpacing.large,
                      ),
                      SwipeSearchBox(
                        onBoxClicked: () =>
                            Get.toNamed(Routes.eventSearchScreen),
                      ),
                      addVerticalSpacing(
                        HelperFunctions.isTabletDevice(context)
                            ? 13.sp
                            : AppSpacing.xLarge,
                      ),
                    ],
                  ),
                  // ────────── UPCOMING EVENTS ──────────
                  SectionHeader(
                    title: "Upcoming Events",
                    onSeeAll: () => Get.toNamed(
                      Routes.upcomingEventScreen,
                      arguments: upcomingEvents,
                    ),
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  Skeletonizer(
                    enabled: state.isFetchingCalendar,
                    child: HorizontalEventCardBuilder(
                      events: state.isFetchingCalendar
                          ? eventLoader
                          : upcomingEvents,
                    ),
                  ),

                  addVerticalSpacing(AppSpacing.large),

                  // ────────── PAST EVENTS ──────────
                  SectionHeader(
                    title: "Past Events",
                    onSeeAll: () => Get.toNamed(
                      Routes.pastEventsScreen,
                      arguments: pastEvents,
                    ),
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  Skeletonizer(
                    enabled: isLoading,
                    child: VerticalEventCardBuilder(
                      events: isLoading ? eventLoader : pastEvents,
                    ),
                  ),
                  addVerticalSpacing(AppSpacing.medium),
                ],
              ),
            ),
          ),

          // ────────── FLOATING MENU ──────────
          Positioned(
            bottom: 20.h,
            right: 15.w,
            child: HomeTopNavItemBox(
              size: HelperFunctions.isTabletDevice(context)
                  ? 45.sp
                  : context.isSmallDevice
                      ? 49.sp
                      : 59.sp,
              iconSize: HelperFunctions.isTabletDevice(context) ? 25 : 32.12,
              bgColor: context.isDarkMode
                  ? context.secondaryColor
                  : context.primaryColor,
              iconColor: context.isDarkMode
                  ? context.greyColor
                  : context.secondaryColor,
              svgPath: AppImage.menuIcon,
              onTapped: () =>
                  ref.read(eventLocalProvider.notifier).openActions(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small reusable header widget
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const SectionHeader({super.key, required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Constants.pageHorizontalPadding,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CustomText(
            text: title,
            color: context.blackColor,
            size: HelperFunctions.isTabletDevice(context) ? 13.sp : 16.sp,
            fontFamily: "Lato",
            weight: FontWeight.w500,
          ),
          CustomTextButton(
            text: "See all",
            textSize: HelperFunctions.isTabletDevice(context) ? 12.sp : 14.sp,
            color: context.isDarkMode ? context.secondaryColor : null,
            weight: FontWeight.w400,
            fontFamily: "Lato",
            onClick: onSeeAll,
          ),
        ],
      ),
    );
  }
}
