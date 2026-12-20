import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/home/views/notification/domain/state/notification_state.dart';

import '../view/notification_view.dart';

class NotificationTabsRow extends StatelessWidget {
  final NotificationTab selectedTab;
  final void Function(NotificationTab tab) onTabChanged;
  final NotificationsViewState state;

  const NotificationTabsRow({
    super.key,
    required this.selectedTab,
    required this.onTabChanged,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    final allCount = state.notifications?.documents?.length ?? 0;
    final readCount = state.notifications?.documents
            ?.where((n) => (n.status ?? '').toLowerCase() == 'read')
            .length ??
        0;
    final unreadCount = state.notifications?.documents
            ?.where((n) => (n.status ?? '').toLowerCase() == 'unread')
            .length ??
        0;

    Widget buildTab(String label, int count, NotificationTab tab) {
      final isActive = selectedTab == tab;
      return GestureDetector(
        onTap: () => onTabChanged(tab),
        child: Container(
          height: 39.h,
          padding: EdgeInsets.symmetric(horizontal: 10.w),
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CustomText(
                    text: label,
                    weight: FontWeight.w600,
                    size:
                        HelperFunctions.isTabletDevice(context) ? 12.sp : 16.sp,
                    color: isActive
                        ? context.textBlackColor
                        : context.textGreyColor,
                  ),
                  addHorizontalSpacing(AppSpacing.xSmall),
                  Container(
                    height: 20.sp,
                    width: 24.sp,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: HexColor("#E9EBEF"),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: CustomText(
                      text: count.toString(),
                      size: HelperFunctions.isTabletDevice(context)
                          ? 8.sp
                          : 12.sp,
                      weight: FontWeight.w500,
                      color: context.textBlackColor,
                    ),
                  ),
                ],
              ),
              Container(
                height: 3.h,
                width: 100.w,
                decoration: BoxDecoration(
                  color: isActive ? Colors.transparent : Colors.transparent,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        buildTab("All", allCount, NotificationTab.all),
        buildTab("Read", readCount, NotificationTab.read),
        buildTab("Unread", unreadCount, NotificationTab.unread),
      ],
    );
  }
}
