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
import 'package:swipe/modules/home/views/notification/domain/view_model/notification_view_model.dart';
import 'package:swipe/modules/home/views/notification/presentation/widget/notification_widgets_exporter.dart';

enum NotificationTab { all, read, unread }

class NotificationView extends HookConsumerWidget {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifState = ref.watch(notificationViewModelProvider);
    final notifier = ref.read(notificationViewModelProvider.notifier);

    final selectedTab = useState(NotificationTab.all);

    final notificationList = notifState.notifications?.documents ?? [];

    // Filter notifications based on selected tab
    final filteredList = switch (selectedTab.value) {
      NotificationTab.read => notificationList
          .where((n) => (n.status ?? '').toLowerCase() == 'read')
          .toList(),
      NotificationTab.unread => notificationList
          .where((n) => (n.status ?? '').toLowerCase() == 'unread')
          .toList(),
      NotificationTab.all => notificationList,
    };

    // Fetch notifications once
    useEffect(() {
      Future.microtask(() => notifier.fetchNotifications());
      return null;
    }, []);

    Future<void> refreshView() async {
      notifier.fetchNotifications();
    }

    return RefreshIndicator(
      color: context.primaryColor,
      backgroundColor: context.whiteColor,
      onRefresh: refreshView,
      child: Scaffold(
        backgroundColor: context.backgroundColor,
        appBar: AppBar(
          leading: GestureDetector(
            onTap: () => Get.back(),
            child: SizedBox(
              height: 40.h,
              width: 40.w,
              child: Center(
                child: SvgPicture.asset(
                  AppImage.mainBackIcon,
                ),
              ),
            ),
          ),
          title: const AppBarTitleText(label: "Notifications"),
        ),
        body: Skeletonizer(
          enabled: notifState.isLoading,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: Constants.pageHorizontalPadding,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                addVerticalSpacing(10),

                /// Top nav tabs (All / Read / Unread)
                NotificationTabsRow(
                  selectedTab: selectedTab.value,
                  onTabChanged: (tab) => selectedTab.value = tab,
                  state: notifState,
                ),

                addVerticalSpacing(20),

                /// Empty state
                if (filteredList.isEmpty)
                  const Expanded(
                    child: Center(child: EmptyNotificationBox()),
                  )

                /// Notification list
                else
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredList.length,
                      separatorBuilder: (_, __) => const CustomDivider(),
                      itemBuilder: (context, index) {
                        final item = filteredList[index];
                        return NotificationItemBox(noticeInfo: item);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
