import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';
import 'package:swipe/modules/events/data/event_view_model.dart';

class EmptyEventsBox extends ConsumerWidget {
  const EmptyEventsBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(eventsViewModelProvider.notifier);
    Future<void> refreshView() async {
      Future.microtask(() {
        notifier.fetchEvents();
      });
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconBuilder(
            iconPath: AppImage.goalBookIcon,
            size: 75.sp,
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomText(
            text: "Opps! it’s still empty",
            size: 16.sp,
            weight: FontWeight.w600,
          ),
          addVerticalSpacing(AppSpacing.medium),
          SizedBox(
            width: 1.sw * .75,
            child: CustomText(
              text:
                  "When you register for or create  an event, you will see them here.",
              size: 13.sp,
              isCenter: true,
              color: context.textGreyColor,
            ),
          ),
          addVerticalSpacing(AppSpacing.large),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SwipeButton(
                width: 221,
                text: "Add event",
                onClick: () {
                  Get.toNamed(Routes.createEventScreen);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
