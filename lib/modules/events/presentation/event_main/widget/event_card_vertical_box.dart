import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/empty_event_box.dart';

class VerticalEventCardBuilder extends StatelessWidget {
  final List<EventInfo> events;
  const VerticalEventCardBuilder({super.key, required this.events});

  @override
  Widget build(BuildContext context) {
    final filtered =
        events.where((e) => (e.image?.isNotEmpty ?? false)).toList();
    if (filtered.isEmpty) return const EmptyEventBox();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Constants.pageHorizontalPadding,
      ),
      child: Column(
        children: List.generate(filtered.length, (i) {
          return Padding(
            padding: EdgeInsets.only(bottom: 10.h),
            child: EventCardVerticalBox(eventInfo: filtered[i]),
          );
        }),
      ),
    );
  }
}

class EventCardVerticalBox extends HookConsumerWidget {
  final EventInfo eventInfo;
  const EventCardVerticalBox({super.key, required this.eventInfo});

  bool get _isFutureEvent => eventInfo.date?.isAfter(DateTime.now()) ?? false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = HiveStorage.userId.toString();
    final canManage = (eventInfo.userId ?? '') == userId;

    return GestureDetector(
      onTap: () {
        ref.read(eventLocalProvider.notifier).updateState({
          "currentEvent": eventInfo,
        });
        Get.toNamed(
          Routes.eventDetailsScreen,
          arguments: eventInfo,
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              height: 1.sh * .15,
              width: 1.sw * .6,
              decoration: BoxDecoration(
                color: context.secondaryColor,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(10),
                ),
              ),
            ),
          ),
          // Main Card
          Container(
            height: 1.sh * .2,
            margin: EdgeInsets.only(top: 10.h, left: 10.w),
            decoration: BoxDecoration(
              color: context.whiteColor,
              borderRadius: BorderRadius.circular(12.r),
              boxShadow: [
                BoxShadow(
                  color: context.blackColor.withValues(alpha: .05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildHeaderImage(context),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CustomText(
                              text: eventInfo.date != null
                                  ? HelperFunctions.formatEventDateShort(
                                      eventInfo.date!.toLocal())
                                  : "No date",
                              size: 12.sp,
                              fontFamily: "Lato",
                              color: HexColor("#A786BE"),
                            ),
                            SizedBox(width: 6),
                            CustomText(
                              text: HelperFunctions.formatEventTime(
                                  eventInfo.time),
                              size: 12.sp,
                              fontFamily: "Lato",
                              color: HexColor("#A786BE"),
                            ),
                          ],
                        ),
                        addVerticalSpacing(4),
                        CustomText(
                          text: eventInfo.title ?? '',
                          fontFamily: "Lato",
                          color: context.textBlackColor,
                          size: 16.sp,
                          weight: FontWeight.bold,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        addVerticalSpacing(4),
                        CustomText(
                          text: eventInfo.address ?? '',
                          fontFamily: "Lato",
                          color: context.ashColor,
                          maxLines: 2,
                          size: 13.sp,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (_isFutureEvent && canManage) ...[
                          addVerticalSpacing(5),
                          Align(
                            alignment: Alignment.centerRight,
                            child: SwipeButton(
                              text: "Edit",
                              width: 80,
                              height: 34,
                              radius: 30,
                              outline: true,
                              textColor: context.primaryColor,
                              color: context.primaryColor,
                              onClick: () {
                                Get.toNamed(
                                  Routes.editEventScreen,
                                  arguments: EventRequestModel(
                                    eventId: eventInfo.id,
                                    userId: eventInfo.userId,
                                    title: eventInfo.title,
                                    description: eventInfo.description,
                                    address: eventInfo.address,
                                    date: eventInfo.date?.toIso8601String(),
                                    time: eventInfo.time,
                                    duration: eventInfo.duration,
                                    maxParticipant: eventInfo.maxParticipant,
                                    type: eventInfo.type,
                                    requiredItems: eventInfo.requiredItems,
                                    image: eventInfo.image,
                                    geoLocation: eventInfo.geoLocation,
                                    city: eventInfo.city,
                                    country: eventInfo.country,
                                    postalCode: eventInfo.postalCode,
                                    amount: eventInfo.amount,
                                    currency: eventInfo.currency,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImage(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(5.sp),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Center(
          child: SwipeImageWidget(
            imageUrl: eventInfo.image ?? "",
            height: 150.h,
            width: 120.w,
            usePlaceholder: true,
            allowFullScreen: true,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
