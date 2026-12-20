import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/events/data/event_provider.dart';
import 'package:swipe/modules/events/data/model/dummy_data.dart';
import 'package:swipe/modules/events/data/model/event_model_res.dart';
import 'package:swipe/modules/events/presentation/event_main/widget/events_widget_exporter.dart';

class UpcomingEventsView extends HookConsumerWidget {
  final List<EventInfo> upcomingEvents;
  const UpcomingEventsView({
    super.key,
    required this.upcomingEvents,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventState = ref.watch(serverEventsProvider);
    bool isLoading = eventState.isFetchingCalendar;

    // ✅ Local search text state
    final searchController = useTextEditingController();
    final searchQuery = useState('');

    // ✅ Filter upcoming events based on search text
    final filteredEvents = useMemoized(() {
      final query = searchQuery.value.toLowerCase();
      if (query.isEmpty) return upcomingEvents;
      return upcomingEvents.where((event) {
        final title = event.title?.toLowerCase() ?? '';
        final city = event.city?.toLowerCase() ?? '';
        final address = event.address?.toLowerCase() ?? '';
        return title.contains(query) ||
            city.contains(query) ||
            address.contains(query);
      }).toList();
    }, [searchQuery.value, upcomingEvents]);

    return Scaffold(
      backgroundColor: context.backgroundColor,
      body: SizedBox(
        height: context.deviceHeight,
        width: context.deviceWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(AppSpacing.xxLarge),

            // Back + Title Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: () => Get.back(),
                  child: SizedBox(
                    height: 40.h,
                    width: 40.w,
                    child: Center(
                      child: SvgPicture.asset(AppImage.mainBackIcon),
                    ),
                  ),
                ),
                CustomText(
                  text: "Upcoming events",
                  size: HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
                  weight: FontWeight.w700,
                  color: context.blackColor,
                  fontFamily: "Lato",
                ),
                SizedBox(width: 40.w),
              ],
            ).paddingSymmetric(horizontal: Constants.pageHorizontalPadding),

            addVerticalSpacing(AppSpacing.medium),

            // ✅ Search Box
            SwipeSearchBox(
              textCtrl: searchController,
              onChanged: (value) {
                searchQuery.value = value;
              },
            ).paddingSymmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),

            addVerticalSpacing(AppSpacing.large),

            CustomText(
              text: "Upcoming events",
              size: 16.sp,
              weight: FontWeight.w500,
              color: context.blackColor,
              fontFamily: "Lato",
            ).paddingSymmetric(horizontal: Constants.pageHorizontalPadding),

            addVerticalSpacing(AppSpacing.small),

            // ✅ Event list (filtered)
            Expanded(
              child: Skeletonizer(
                enabled: isLoading,
                child: VerticalEventCardBuilder(
                  events: isLoading ? eventLoader : filteredEvents,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
