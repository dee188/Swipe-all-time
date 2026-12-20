import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/swipe_image_render.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/home/views/notification/data/model/notification_model_res.dart';
import 'package:swipe/modules/home/views/notification/domain/view_model/notification_view_model.dart';

class NotificationItemBox extends ConsumerWidget {
  final NotificationData noticeInfo;

  const NotificationItemBox({super.key, required this.noticeInfo});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(notificationViewModelProvider);
    final notifier = ref.read(notificationViewModelProvider.notifier);
    final isUnread = (noticeInfo.status ?? '').toLowerCase() == 'unread';
    final isUpdating = state.isUpdating;

    return GestureDetector(
      onTap: () {
        if ((noticeInfo.status ?? '').toLowerCase() == 'unread' &&
            noticeInfo.id != null) {
          notifier.updateNotification(notificationId: noticeInfo.id!);
        }
      },
      child: Opacity(
        opacity: isUpdating ? 0.6 : 1.0, // Dim while loading
        child: Container(
          padding: EdgeInsets.symmetric(
            vertical: 10.h,
            horizontal: 8.w,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Unread blue dot
              if (isUnread)
                Container(
                  height: 10.h,
                  width: 10.w,
                  margin: EdgeInsets.only(left: 6.w, top: 4.h),
                  decoration: const BoxDecoration(
                    color: Colors.lightBlue,
                    shape: BoxShape.circle,
                  ),
                ),
              if (isUnread) SizedBox(width: 8.w),

              /// Avatar
              ClipRRect(
                borderRadius: BorderRadius.circular(100),
                child: SwipeImageWidget(
                  imageUrl: noticeInfo.user?.profileImg ??
                      HelperFunctions.getRandomImageUrl(),
                  height: 40.h,
                  width: 40.h,
                  usePlaceholder: true,
                  fit: BoxFit.cover,
                ),
              ),
              addHorizontalSpacing(12),

              /// Notification details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: noticeInfo.message ?? '',
                      weight: FontWeight.w600,
                      color: context.blackColor,
                      size: 14.sp,
                      maxLines: 2,
                    ),
                    addVerticalSpacing(6),
                    CustomText(
                      text: HelperFunctions.notificationDateFormater(
                        DateTime.fromMillisecondsSinceEpoch(
                          noticeInfo.timestamp ?? 0,
                        ),
                      ),
                      size: 12.sp,
                      color: Colors.grey,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
