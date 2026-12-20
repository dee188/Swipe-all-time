import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/events/data/event_provider.dart';

import 'events_widget_exporter.dart';

class CreateEventPreviewBox extends ConsumerWidget {
  const CreateEventPreviewBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsState = ref.watch(serverEventsProvider);

    if (eventsState.activeEventRequestModel == null) {
      return Center(
        child: Text(
          "No event details available to preview.",
          style: TextStyle(
            fontSize: 16.sp,
            fontWeight: FontWeight.w500,
            color: Colors.grey,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FirstCreateEventBox(isPreview: true),
        SizedBox(height: 20.h),
        SecondCreateEventBox(isPreview: true),
      ],
    );
  }
}
