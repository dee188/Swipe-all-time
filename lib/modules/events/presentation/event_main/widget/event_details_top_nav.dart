import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';

class EventDetailsTopNavRow extends ConsumerWidget {
  final EventInfo eventInfo;
  const EventDetailsTopNavRow({
    super.key,
    required this.eventInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final String currentDistance =
    //     ref.read(serverEventsProvider.notifier).getDistance(
    //           lat: eventInfo.geoLocation!.first,
    //           lng: eventInfo.geoLocation!.last,
    //         );
    // log.d("::::The current distance is ::: $currentDistance");
    return Positioned(
      top: 60,
      left: Constants.pageHorizontalPadding,
      right: Constants.pageHorizontalPadding,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              Get.back();
            },
            child: Container(
              height: 35.sp,
              width: 35.sp,
              decoration: BoxDecoration(
                color: context.whiteColor.withValues(alpha: .4),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: Colors.white.withValues(alpha: .1),
                  width: 1.w,
                ),
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: context.isDarkMode
                    ? context.secondaryColor
                    : context.blackColor,
                size: 16.sp,
              ),
            ),
          ),
          // GestureDetector(
          //   onTap: () {
          //     // Get.back();
          //   },
          //   child: ClipRRect(
          //     child: BackdropFilter(
          //       filter: ImageFilter.blur(sigmaX: 10, sigmaY: 20),
          //       child: Container(
          //         height: 40,
          //         padding: EdgeInsets.symmetric(horizontal: 12),
          //         decoration: BoxDecoration(
          //             color: Colors.white.withValues(alpha:0.2),
          //             borderRadius: BorderRadius.circular(32),
          //             border: Border.all(
          //               color: Colors.white,
          //               width: 1,
          //             )),
          //         child: Row(children: [
          //           IconBuilder(
          //             iconPath: AppImage.directionIcon,
          //             size: 12.21,
          //             color: context.whiteColor,
          //           ),
          //           addHorizontalSpacing(
          //             AppSpacing.small,
          //           ),
          //           CustomText(
          //             text: currentDistance,
          //             size: HelperFunctions.isTabletDevice(context) ? 10 : 16,
          //             weight: FontWeight.w500,
          //             fontFamily: "Lato",
          //             color: context.whiteColor,
          //           ),
          //         ]),
          //       ),
          //     ),
          //   ),
          // ),
        ],
      ),
    );
  }
}
