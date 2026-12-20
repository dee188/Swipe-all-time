import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/profile/view_model/insight_view_model.dart';

class EventDetailsBody extends HookConsumerWidget {
  final EventInfo eventInfo;
  final bool amOwner;
  const EventDetailsBody({
    super.key,
    required this.eventInfo,
    required this.amOwner,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(insightViewModelProvider.notifier);

    // Fetch extra organizer profile stats if needed
    useEffect(() {
      Future.microtask(() {
        if (eventInfo.user?.id != null) {
          notifier.fetchOtherProfileStats(userId: eventInfo.user!.id!);
        } else if (eventInfo.userId != null) {
          notifier.fetchOtherProfileStats(userId: eventInfo.userId!);
        }
      });
      return null;
    }, []);

    final profileState = ref.watch(insightViewModelProvider);
    final isLoadingUserInfo = profileState.isFetchingProfileStats;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        addVerticalSpacing(
            HelperFunctions.isTabletDevice(context) ? 16.sp : AppSpacing.large),

        /// 📌 Event Title
        CustomText(
          text: eventInfo.title ?? "",
          size: HelperFunctions.isTabletDevice(context) ? 18.sp : 24.sp,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          weight: FontWeight.w500,
          fontFamily: "Lato",
        ),

        addVerticalSpacing(
            HelperFunctions.isTabletDevice(context) ? 18.sp : AppSpacing.large),

        /// 📌 Location & Date Row
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Row(
                children: [
                  IconBuilder(
                    iconPath: AppImage.locationIcon,
                    color: context.purpleColor,
                    size:
                        HelperFunctions.isTabletDevice(context) ? 16.sp : 24.sp,
                  ),
                  addHorizontalSpacing(AppSpacing.small),
                  Flexible(
                    child: CustomText(
                      text: "${eventInfo.address}, ${eventInfo.country}",
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      color: context.textBlackColor,
                      size: HelperFunctions.isTabletDevice(context)
                          ? 10.sp
                          : 14.sp,
                      fontFamily: "Lato",
                    ),
                  ),
                ],
              ),
            ),
            addHorizontalSpacing(AppSpacing.medium),
            Flexible(
              child: Row(
                children: [
                  IconBuilder(
                    iconPath: AppImage.calendarIcon,
                    color: context.purpleColor,
                    size:
                        HelperFunctions.isTabletDevice(context) ? 16.sp : 24.sp,
                  ),
                  addHorizontalSpacing(AppSpacing.small),
                  Flexible(
                    child: FittedBox(
                      child: CustomText(
                        text:
                            "${DateFormat("MMM dd, y; ").format(eventInfo.date!)} ${eventInfo.time}",
                        maxLines: 1,
                        size: HelperFunctions.isTabletDevice(context)
                            ? 10.sp
                            : 14.sp,
                        color: context.textBlackColor,
                        fontFamily: "Lato",
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        addVerticalSpacing(
            HelperFunctions.isTabletDevice(context) ? 16.sp : AppSpacing.large),

        /// 📌 About Event
        CustomText(
          text: "About Event",
          color: context.blackColor,
          size: HelperFunctions.isTabletDevice(context) ? 14.sp : 18.sp,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(AppSpacing.small),
        CustomText(
          text: eventInfo.description ?? "",
          color: context.ashColor,
          fontFamily: "Lato",
        ),

        addVerticalSpacing(AppSpacing.medium),

        /// 📌 Organizer Section
        CustomText(
          text: "Organizer",
          color: context.blackColor,
          size: HelperFunctions.isTabletDevice(context) ? 13.sp : 18.sp,
          fontFamily: "Lato",
        ),
        addVerticalSpacing(AppSpacing.medium),

        Skeletonizer(
          enabled: isLoadingUserInfo,
          child: GestureDetector(
            onTap: () {
              Get.toNamed(
                Routes.userDetailsScreen,
                arguments: {
                  "userId": eventInfo.user?.id ?? eventInfo.userId,
                  "imageUrl": eventInfo.user?.profileImg ?? '',
                },
              );
            },
            child: Row(
              children: [
                /// Use nested `user` if available, else fallback to profile stats
                ProfileImageBuilder(
                  radius: 25,
                  imageUrl: eventInfo.user?.profileImg ??
                      profileState.profileStats?.data?.profileImg ??
                      "",
                ),
                addHorizontalSpacing(AppSpacing.small),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: eventInfo.user?.name ??
                          profileState.profileStats?.data?.name ??
                          "Unknown",
                      color: context.blackColor,
                      weight: FontWeight.w500,
                      size: HelperFunctions.isTabletDevice(context)
                          ? 10.sp
                          : 14.sp,
                      fontFamily: "Lato",
                    ),
                    CustomText(
                      text: "Convener",
                      color: context.ashColor,
                      fontFamily: "Lato",
                      size: HelperFunctions.isTabletDevice(context)
                          ? 10.sp
                          : 14.sp,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        addVerticalSpacing(30),
      ],
    ).paddingSymmetric(
      horizontal: Constants.pageHorizontalPadding,
    );
  }
}
