import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/events/data/model/event_calender_res.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/shared/widget/custom_date_picker.dart';

class ScheduledCardBuilder extends ConsumerWidget {
  final List<CalenderList> events;
  const ScheduledCardBuilder({
    super.key,
    required this.events,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final DateTime selectedDate = ref.watch(selectedScheduleDate);
    List<CalenderList> filteredEvents = events
        .where((event) =>
            DateFormat("y-MM-dd").format(event.eventDate!) ==
            DateFormat("y-MM-dd").format(selectedDate))
        .toList();
    if (filteredEvents.isEmpty) {
      return EmptyScheduledEventCard();
    }
    return Expanded(
      child: ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(vertical: AppSpacing.medium),
        itemBuilder: (cxt, index) {
          return ScheduledEventItemCard(
            eventInfo: filteredEvents[index],
          );
        },
        separatorBuilder: (_, __) {
          return addVerticalSpacing(AppSpacing.medium);
        },
        itemCount: filteredEvents.length,
      ),
    );
  }
}

class ScheduledEventItemCard extends ConsumerWidget {
  final CalenderList eventInfo;
  const ScheduledEventItemCard({
    super.key,
    required this.eventInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: 84,
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 15,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(7),
        color: context.whiteColor,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                CustomText(
                  text: HelperFunctions.formatCustomDate(
                    eventInfo.eventDate!,
                  ),
                  size: 10,
                  fontFamily: "Lato",
                  color: HexColor("#A786BE"),
                ),
                CustomText(
                  text: eventInfo.eventTitle!,
                  size: 14,
                  fontFamily: "Lato",
                  weight: FontWeight.w500,
                  color: context.violetColor,
                ),
              ],
            ),
          ),
          PopupMenuButton(
            elevation: 4,
            splashRadius: 0,
            position: PopupMenuPosition.under,
            color: context.backgroundColor,
            shadowColor: context.borderColor.withValues(alpha: 0.3),
            itemBuilder: (axt) {
              return ["View Event", "Remove from Schedule"].map(
                (value) {
                  return PopupMenuItem(
                    value: value,
                    child: CustomText(
                      text: value,
                      fontFamily: "Lato",
                      color: value.contains("Remove")
                          ? ThemeColors.redColor
                          : context.blackColor,
                    ),
                    onTap: () {
                      if (value == "Remove from Schedule") {
                        // ref.read(eventLocalProvider.notifier).manageCard(
                        //       context,
                        //       value,
                        //       eventInfo: eventInfo,
                        //     );
                      } else {
                        ref.read(eventLocalProvider.notifier).updateState({
                          "currentEvent": eventInfo,
                        });
                        Get.toNamed(
                          Routes.eventDetailsScreen,
                          arguments: eventInfo,
                        );
                      }
                    },
                  );
                },
              ).toList();
            },
            child: Icon(
              Icons.more_vert,
              color: context.blackColor,
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyScheduledEventCard extends StatelessWidget {
  const EmptyScheduledEventCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          addVerticalSpacing(AppSpacing.xLarge),
          Image.asset(
            AppImage.emptyCalendar,
            height: 63.31,
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomText(
            text: "No scheduled events today",
            size: 16,
            weight: FontWeight.w600,
            color: context.blackColor,
          ),
          addVerticalSpacing(AppSpacing.xSmall),
          SizedBox(
            width: 200,
            child: CustomText(
              text: "When you register for an event, you will see them here.",
              isCenter: true,
              letterSpacing: -.5,
              color: context.ashColor,
            ),
          ),
        ],
      ),
    );
  }
}
