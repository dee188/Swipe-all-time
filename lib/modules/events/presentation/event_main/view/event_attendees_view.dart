import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/events/data/model/event_members_res.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/empty_event_box.dart';

class EventAttendeesView extends HookConsumerWidget {
  const EventAttendeesView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(serverEventsProvider);
    final attendee = eventState.members;
    final eventInfo = ref.read(eventLocalProvider).currentEventInfo!;
    useEffect(
      () {
        Future.microtask(() {
          ref
              .read(serverEventsProvider.notifier)
              .getEventAttendances(eventInfo.id!);
        });
        return null;
      },
      [],
    );

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        title: AppBarTitleText(label: "Registered Attendees"),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: attendee.isEmpty
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  EmptyEventBox(
                    message: "No attendees registered yet!",
                  )
                ],
              )
            : ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(vertical: AppSpacing.small),
                itemBuilder: (cxt, index) {
                  final attendeeInfo = attendee[index];
                  return AttendeeInfoBox(
                    userInfo: attendeeInfo,
                  );
                },
                separatorBuilder: (_, __) {
                  return CustomDivider();
                },
                itemCount: attendee.length,
              ),
      ),
    );
  }
}

class AttendeeInfoBox extends StatelessWidget {
  final MembersList userInfo;
  const AttendeeInfoBox({
    super.key,
    required this.userInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70.h,
      width: double.infinity,
      color: Colors.transparent,
      alignment: Alignment.center,
      child: Row(
        children: [
          ProfileImageBuilder(
            imageUrl: userInfo.profileImg!,
            radius: 16.r,
          ),
          addHorizontalSpacing(AppSpacing.small),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CustomText(
                text: userInfo.fullName ?? "",
                color: context.blackColor,
                weight: FontWeight.w500,
                fontFamily: "Lato",
              ),
              CustomText(
                text: DateFormat("dd MMM, y").format(userInfo.eventDate!),
                color: context.ashColor,
                fontFamily: "Lato",
              ),
            ],
          ),
        ],
      ),
    );
  }
}
