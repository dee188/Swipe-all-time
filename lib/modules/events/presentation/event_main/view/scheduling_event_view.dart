import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';
import 'package:swipe/modules/events/presentation/shared/widget/custom_date_picker.dart';

class SchedulingEventView extends HookConsumerWidget {
  const SchedulingEventView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(eventsViewModelProvider.notifier);
    final state = ref.watch(eventsViewModelProvider);

    final myEvents = state.calendar;
    bool isLoading = state.isFetchingCalendar;

    Future<void> refreshView() async {
      await notifier.fetchCalendar(
        userId: HiveStorage.userId.toString(),
      );
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: AppBar(
          title: AppBarTitleText(label: "Your Schedule"),
        ),
        body: Container(
          height: context.deviceHeight,
          width: context.deviceWidth,
          padding: EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding,
          ),
          child: Skeletonizer(
            enabled: isLoading,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomDatePickerScreen(
                  events: myEvents,
                  initialDate: DateTime.now(),
                  firstDate: DateTime.now(),
                  lastDate: DateTime(DateTime.now().year + 1),
                ),
                addVerticalSpacing(AppSpacing.large),
                CustomText(
                  text: "Events",
                  color: context.blackColor,
                  weight: FontWeight.w500,
                  size: 18,
                ),
                ScheduledCardBuilder(
                  events: myEvents,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
