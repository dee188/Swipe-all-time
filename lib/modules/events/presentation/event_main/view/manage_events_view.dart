import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/events/data/model/dummy_data.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/manage_event_provider.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';

class ManageEventsView extends HookConsumerWidget {
  const ManageEventsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    useEffect(() {
      Future.microtask(
        () {
          // ref
          //     .read(serverEventsProvider.notifier)
          //     .getMyEvents(showLoader: false);
          ref.read(globalBuildContextProvider.notifier).state = context;
        },
      );
      return null;
    }, []);

    final manageEventState = ref.watch(
      manageEventProvider,
    );
    final eventInfo = ref.watch(serverEventsProvider);

    bool isPast = manageEventState.activeTab == "Past Event";
    bool isLoadingPast = eventInfo.isFetchingCalendar;
    bool isLoadingFuture = eventInfo.isFetchingCalendar;

    final events = isPast
        ? (isLoadingPast ? eventLoader : eventInfo.list)
        : (isLoadingFuture ? eventLoader : eventInfo.list);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: CustomText(
          text: "Manage Event",
          size: 16,
          weight: FontWeight.w700,
          fontFamily: "Lato",
          color: context.blackColor,
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding:
            EdgeInsets.symmetric(horizontal: Constants.pageHorizontalPadding),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (events.length > 10) ...[
            addVerticalSpacing(AppSpacing.medium),
            SwipeSearchBox(),
          ],
          addVerticalSpacing(AppSpacing.large),
          Row(
            children: [
              ManageEventTab(label: "Past Event"),
              ManageEventTab(label: "Upcoming Event"),
            ],
          ),
          Expanded(
            child: Skeletonizer(
              enabled: isPast ? isLoadingPast : isLoadingFuture,
              child: HorizontalEventCardBuilder(
                events: events,
                sidePadding: EdgeInsets.symmetric(vertical: AppSpacing.xLarge),
                isScrollable: true,
                isCardManageable: true,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class ManageEventTab extends ConsumerWidget {
  final String label;
  const ManageEventTab({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ManageEventState manageEventState = ref.watch(manageEventProvider);
    bool isSelected = manageEventState.activeTab == label;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref
              .read(
            manageEventProvider.notifier,
          )
              .updateState(
            {"activeTab": label},
          );
        },
        child: Container(
          height: 39,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                width: 1.5,
                color: isSelected ? context.blackColor : Colors.transparent,
              ),
            ),
          ),
          child: CustomText(
            text: label,
            size: 16.sp,
            weight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? context.blackColor : context.ashColor,
            fontFamily: "Lato",
          ),
        ),
      ),
    );
  }
}
