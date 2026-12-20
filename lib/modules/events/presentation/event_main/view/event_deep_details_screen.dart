import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';

class EventDeepDetailsScreen extends HookConsumerWidget {
  const EventDeepDetailsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(eventsViewModelProvider.notifier);
    final localState = ref.watch(eventLocalProvider);
    final state = ref.watch(eventsViewModelProvider);

    final EventInfo? eventInfo = localState.currentEventInfo;
    final isLoading = localState.loadingEventDetails;

    // Fetch eventId from arguments (if available)
    final args = Get.arguments;
    final String? eventIdFromArgs =
        (args is Map<String, dynamic> && args['eventId'] is String)
            ? args['eventId']
            : null;
    final eventId = eventIdFromArgs ?? eventInfo?.id ?? '';

    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;
        if (eventId.isNotEmpty) {
          notifier.fetchEventMembers(eventId: eventId);
        } else {
          log.d(
              '⚠️ EventDeepDetailsScreen: no eventId found to fetch attendees.');
        }
      });
      return null;
    }, [eventId]);

    if (isLoading || eventInfo == null || eventInfo.id == null) {
      return Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: AppBar(
          backgroundColor: context.backgroundColor,
          elevation: 0,
          centerTitle: true,
          title: Text(
            "Event Details",
            style: TextStyle(
              color: context.blackColor,
              fontSize: 22.sp,
              fontWeight: FontWeight.bold,
              fontFamily: "Lato",
            ),
          ),
        ),
        body: SizedBox(
          height: context.deviceHeight,
          width: context.deviceWidth,
          child: Center(
            child: RotatingImageLoader(
              imagePath: AppImage.loader,
              size: 40.sp,
            ),
          ),
        ),
      );
    }

    // Who am I?
    final userId = HiveStorage.userId.toString();

    // Am I the event owner?
    final amOwner = (eventInfo.userId?.toString() ?? '') == userId;

    // Already joined?
    final joined = state.members.any(
      (m) => (m.userId?.toString() ?? m.id?.toString() ?? '') == userId,
    );

    final showAttendCta = !amOwner && !joined;

    // 🕒 Compute event timing
    bool isPastEvent = false;
    try {
      final dateStr = eventInfo.date ?? '';
      final timeStr = eventInfo.time ?? '00:00';
      final duration = eventInfo.duration ?? 0;

      // Parse "2025-11-17 11:00"
      final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
      final DateTime startDateTime = fmt.parse('$dateStr $timeStr');

      // Calculate end time (using duration in hours)
      final DateTime endDateTime = startDateTime.add(Duration(hours: duration));

      // Compare with now
      final now = DateTime.now();
      isPastEvent = now.isAfter(endDateTime);
    } catch (e) {
      log.d('⚠️ Failed to parse event date/time: $e');
    }

    // Banner URL
    final eventBanner = HelperFunctions.getFileUrl(
      fileId: eventInfo.image ?? '',
      bucketId: ApiConstants.eventBucketId,
    );

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SizedBox(
        height: context.deviceHeight,
        width: context.deviceWidth,
        child: SingleChildScrollView(
          child: Column(
            children: [
              Stack(
                children: [
                  SwipeImageWidget(
                    imageUrl: eventBanner,
                    height: 0.5.sh,
                    width: 1.sw,
                    usePlaceholder: true,
                    allowFullScreen: true,
                  ),
                  EventDetailsTopNavRow(eventInfo: eventInfo),
                ],
              ),
              EventDetailsBody(
                eventInfo: eventInfo,
                amOwner: amOwner,
              ),
              if (isPastEvent)
                Padding(
                  padding: EdgeInsets.only(top: 16.h, bottom: 20.h),
                  child: Text(
                    'This event has ended',
                    style: TextStyle(
                      fontSize: 16.sp,
                      color: Colors.grey,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),

      // ✅ Hide CTA for all users if event is past
      // ✅ Show when upcoming or ongoing
      bottomNavigationBar: !isPastEvent
          ? Container(
              padding: EdgeInsets.only(
                left: Constants.pageHorizontalPadding,
                right: Constants.pageHorizontalPadding,
                bottom: 20.h,
              ),
              child: SwipeButton(
                width: 200,
                text: showAttendCta ? 'Attend' : 'View Event Pass',
                onClick: showAttendCta
                    ? () async {
                        if (eventId.isNotEmpty) {
                          await notifier.joinEvent(
                            eventId: eventId,
                            attendeeId: userId,
                            eventInfo: eventInfo,
                          );
                          await notifier.fetchEventMembers(eventId: eventId);
                        } else {
                          log.d('❌ No eventId found to join event.');
                        }
                      }
                    : () => Get.toNamed(
                          Routes.eventPassScreen,
                          arguments: eventInfo,
                        ),
              ),
            )
          : null,
    );
  }
}
