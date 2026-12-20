import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/core/widget/swipe_button.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/event_details_body.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/event_details_top_nav.dart';

class EventDetailsScreen extends HookConsumerWidget {
  final EventInfo eventInfo;
  const EventDetailsScreen({
    super.key,
    required this.eventInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(eventsViewModelProvider.notifier);
    final state = ref.watch(eventsViewModelProvider);

    // Fetch event members on first render
    useEffect(() {
      Future.microtask(() {
        ref.read(globalBuildContextProvider.notifier).state = context;
        if (eventInfo.id != null) {
          notifier.fetchEventMembers(eventId: eventInfo.id!);
        }
      });
      return null;
    }, [eventInfo.id]);

    final userId = HiveStorage.userId.toString();

    // Check if user is owner or already joined
    final amOwner =
        (eventInfo.user?.id?.toString() ?? eventInfo.userId ?? '') == userId;

    final joined = state.members
        .any((m) => (m.userId?.toString() ?? m.id?.toString() ?? '') == userId);

    final showAttendCta = !amOwner && !joined;

    // 🕒 Check if event is past or ongoing
    bool isPastEvent = false;
    try {
      final dateStr = eventInfo.date ?? '';
      final timeStr = eventInfo.time ?? '00:00';
      final duration = eventInfo.duration ?? 0;

      // Example: 2025-11-17 11:00
      final DateFormat fmt = DateFormat('yyyy-MM-dd HH:mm');
      final startDateTime = fmt.parse('$dateStr $timeStr');
      final endDateTime = startDateTime.add(Duration(hours: duration));
      final now = DateTime.now();

      // If current time is after the end time, event is in the past
      isPastEvent = now.isAfter(endDateTime);
    } catch (e) {
      LoggerService.logError(error: e);
    }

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
                    imageUrl: eventInfo.image ?? '',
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

      // ✅ Hide button for ALL users if event has ended
      bottomNavigationBar: !isPastEvent && (showAttendCta || joined)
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
                        final eventId = eventInfo.id ?? '';
                        final attendeeId = userId;
                        final amountStr =
                            eventInfo.amount?.toString().trim() ?? '';

                        if (eventId.isEmpty) {
                          log.d('❌ No eventId found to join event.');
                          return;
                        }

                        // ✅ Safe parse for amount
                        final amountValue = double.tryParse(amountStr) ?? 0.0;

                        if (amountStr.isNotEmpty &&
                            double.tryParse(amountStr) == null) {
                          log.d(
                              '⚠️ Invalid event amount "$amountStr" — defaulting to 0.0');
                        }

                        await notifier.joinEvent(
                          eventId: eventId,
                          attendeeId: attendeeId,
                          eventInfo: eventInfo.copyWith(
                              amount: amountValue.toString()),
                        );
                      }
                    : () {
                        Get.toNamed(
                          Routes.eventPassScreen,
                          arguments: eventInfo,
                        );
                      },
              ),
            )
          : null,
    );
  }
}

class EventPlanInfoBuilder extends ConsumerWidget {
  final String eventName;
  final String eventPrice;

  const EventPlanInfoBuilder({
    super.key,
    required this.eventName,
    required this.eventPrice,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      height: 90.h,
      width: 1.sw,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10.66),
        color: context.whiteColor,
      ),
      child: Row(
        children: [
          Image.asset(
            AppImage.handLogo2,
            height: 45.h,
          ),
          addHorizontalSpacing(AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CustomText(
                  text: eventName,
                  size: 15.sp,
                  weight: FontWeight.w600,
                  color: context.blackColor,
                  fontFamily: "Lato",
                ),
                CustomText(
                  text: "Swipe: Dating • \$$eventPrice",
                  size: 12.sp,
                  color: context.textSecondaryColor.withValues(alpha: 0.6),
                  fontFamily: "Lato",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
