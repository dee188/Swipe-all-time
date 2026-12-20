import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/local_storage.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/data/model/event_req_model.dart';
import 'package:swipe/modules/events/presentation/event_main/view_model/event_notifier.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/empty_event_box.dart';

class HorizontalEventCardBuilder extends StatelessWidget {
  final List<EventInfo> events;
  final EdgeInsetsGeometry? sidePadding;
  final bool isScrollable, isCardManageable;

  const HorizontalEventCardBuilder({
    super.key,
    this.sidePadding,
    required this.events,
    this.isScrollable = true,
    this.isCardManageable = false,
  });

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const EmptyEventBox();

    return SizedBox(
      height: 1.sh * .32,
      child: ListView.separated(
        shrinkWrap: true,
        physics: isScrollable ? null : const NeverScrollableScrollPhysics(),
        scrollDirection: Axis.horizontal,
        padding: sidePadding ??
            const EdgeInsets.symmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),
        itemBuilder: (cxt, index) {
          final eventInfo = events[index];
          return SizedBox(
            width: 250,
            child: EventCardHorizontalBox(eventInfo: eventInfo),
          );
        },
        separatorBuilder: (_, __) => SizedBox(width: 15.w),
        itemCount: events.length,
      ),
    );
  }
}

class EventCardHorizontalBox extends ConsumerWidget {
  final EventInfo eventInfo;
  const EventCardHorizontalBox({super.key, required this.eventInfo});

  bool get _isFutureEvent =>
      eventInfo.date != null && eventInfo.date!.isAfter(DateTime.now());

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = HiveStorage.userId?.toString() ?? "";
    final bool canManage = eventInfo.userId?.trim() == userId.trim();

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
      child: SizedBox(
        height: 1.sh * 0.33,
        child: Stack(
          children: [
            const SizedBox(height: 334, width: 252),
            Positioned(
              top: 0,
              left: 0,
              child: Row(
                children: [
                  Container(
                    height: 1.sh * .15,
                    width: 1.sw * .4,
                    decoration: BoxDecoration(
                      color: context.secondaryColor,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(9),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 10,
              top: 5,
              bottom: 0,
              right: 0,
              child: Container(
                margin: EdgeInsets.symmetric(vertical: 5.h),
                height: double.infinity,
                decoration: BoxDecoration(
                  color: context.whiteColor,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: .05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildHeaderImage(context),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.all(10.sp),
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
                              text: eventInfo.title ?? 'Untitled Event',
                              fontFamily: "Lato",
                              size: 16.sp,
                              weight: FontWeight.bold,
                              color: context.textBlackColor,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            CustomText(
                              text: eventInfo.address ?? 'No address provided',
                              fontFamily: "Lato",
                              size: 13.sp,
                              color: context.ashColor,
                              maxLines: 2,
                              overflow: TextOverflow.clip,
                            ),
                            if ((eventInfo.participantsCount ?? 0) > 0) ...[
                              Row(
                                children: [
                                  StackImageBuilder(
                                    totalCount:
                                        eventInfo.participantsCount ?? 0,
                                    imageBorderColor: context.whiteColor,
                                    imageRadius: 16.r,
                                    imageBorderWidth: 1,
                                    imageSource: StackImageSource.network,
                                    imageList: imageUrls
                                        .take(eventInfo.participantsCount ?? 0)
                                        .toList(),
                                  ),
                                  SizedBox(width: 6.w),
                                  CustomText(
                                    text:
                                        "+${eventInfo.participantsCount} more",
                                    fontFamily: "Lato",
                                    size: 12.sp,
                                    color: context.ashColor,
                                  ),
                                ],
                              ),
                            ],
                            if (_isFutureEvent && canManage) ...[
                              addVerticalSpacing(5),
                              Align(
                                alignment: Alignment.centerRight,
                                child: _buildEditButton(context),
                              ),
                              addVerticalSpacing(5),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderImage(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(5.sp),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: SizedBox(
          width: double.infinity,
          height: 135.h,
          child: SwipeImageWidget(
            imageUrl: eventInfo.image ?? "",
            usePlaceholder: true,
            allowFullScreen: true,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }

  Widget _buildEditButton(BuildContext context) {
    return InkWell(
      onTap: () {
        final editableModel = EventRequestModel(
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
        );
        Get.toNamed(Routes.editEventScreen, arguments: editableModel);
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 20.w,
          vertical: 2.h,
        ),
        decoration: BoxDecoration(
          border: Border.all(
            width: 1.w,
            color: HexColor('#BC16F6'),
          ),
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: CustomText(
          text: "Edit",
          color: HexColor('#BC16F6'),
          fontFamily: "Lato",
          size: 12.sp,
          weight: FontWeight.w600,
        ),
      ),
    );
  }
}
