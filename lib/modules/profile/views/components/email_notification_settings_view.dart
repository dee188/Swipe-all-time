import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/model/notification_settings_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';
import 'package:swipe/modules/profile/views/components/account_widgets_exporter.dart';
import 'package:swipe/modules/profile/views/widgets/notification_item_box.dart';

class EmailNotificationSettingsView extends ConsumerWidget {
  const EmailNotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final vm = ref.read(profileViewModelProvider.notifier);

    final notif = (state.notificationSettingsModel?.data?.isNotEmpty ?? false)
        ? state.notificationSettingsModel!.data!.first
        : null;

    // Build a full NotificationInfo snapshot from current state
    NotificationInfo infoFromCurrent() {
      return NotificationInfo(
        turnOnAllNotifications: notif?.turnOnAllNotifications ?? false,
        turnOffAllNotifications: notif?.turnOffAllNotifications ?? false,
        eventNotifications: notif?.eventNotifications ?? false,
        chatNotifications: notif?.chatNotifications ?? false,
        matchNotifications: notif?.matchNotifications ?? false,
        likesNotifications: notif?.likesNotifications ?? false,
        specialOfferNotifications: notif?.specialOfferNotifications ?? false,
        appUpdateNotifications: notif?.appUpdateNotifications ?? false,
      );
    }

    // Return a new NotificationInfo with one field overridden
    NotificationInfo infoWithOverride({
      bool? enableAllNotifications,
      bool? muteAllNotifications,
      bool? eventNotifications,
      bool? chatNotifications,
      bool? matchNotifications,
      bool? likesNotifications,
      bool? specialOfferNotifications,
      bool? appUpdateNotifications,
    }) {
      final base = infoFromCurrent();
      return NotificationInfo(
        turnOnAllNotifications:
            enableAllNotifications ?? base.turnOnAllNotifications,
        turnOffAllNotifications:
            muteAllNotifications ?? base.turnOffAllNotifications,
        eventNotifications: eventNotifications ?? base.eventNotifications,
        chatNotifications: chatNotifications ?? base.chatNotifications,
        matchNotifications: matchNotifications ?? base.matchNotifications,
        likesNotifications: likesNotifications ?? base.likesNotifications,
        specialOfferNotifications:
            specialOfferNotifications ?? base.specialOfferNotifications,
        appUpdateNotifications:
            appUpdateNotifications ?? base.appUpdateNotifications,
      );
    }

    Future<void> patch(NotificationInfo info) async {
      await vm.patchNotification(notificationInfo: info);
    }

    return Scaffold(
      backgroundColor: context.backgroundColor,
      appBar: AppBar(
        leading: GestureDetector(
          onTap: () => Get.back(),
          child: SizedBox(
            height: 24.h,
            width: 24.w,
            child: Center(
              child: SvgPicture.asset(
                AppImage.backIcon,
                colorFilter: ColorFilter.mode(
                  context.primaryColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Container(
        height: context.deviceHeight,
        width: context.deviceWidth,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            addVerticalSpacing(10),
            PageHeaderText(label: "Email Notification"),
            addVerticalSpacing(30),
            CustomText(
              text: "All Notifications",
              size: 16.sp,
              weight: FontWeight.w500,
              color: context.blackColor,
            ),
            addVerticalSpacing(10),
            AccountItemSessionBox(
              children: [
                NotificationItemBox(
                  label: "Enable All Notifications",
                  description:
                      "By having this disabled, you may miss a connection.",
                  switchInitialState: notif?.turnOnAllNotifications ?? false,
                  maxLines: 2,
                  onChange: (isEnable) =>
                      patch(infoWithOverride(enableAllNotifications: isEnable)),
                ),
                addVerticalSpacing(15),
                NotificationItemBox(
                  label: "Mute all Notifications",
                  description: "Enable notifications to mute.",
                  switchInitialState: notif?.turnOffAllNotifications ?? false,
                  onChange: (isEnable) =>
                      patch(infoWithOverride(muteAllNotifications: isEnable)),
                ),
              ],
            ),
            addVerticalSpacing(20),
            CustomText(
              text: "Notification type",
              size: 16,
              weight: FontWeight.w500,
              color: context.blackColor,
            ),
            addVerticalSpacing(10),
            AccountItemSessionBox(
              children: [
                NotificationItemBox(
                  label: "Event",
                  switchInitialState: notif?.eventNotifications ?? false,
                  onChange: (isEnable) =>
                      patch(infoWithOverride(eventNotifications: isEnable)),
                ),
                addVerticalSpacing(15),
                NotificationItemBox(
                  label: "Chat",
                  switchInitialState: notif?.chatNotifications ?? false,
                  onChange: (isEnable) =>
                      patch(infoWithOverride(chatNotifications: isEnable)),
                ),
                addVerticalSpacing(15),
                NotificationItemBox(
                  label: "Match",
                  switchInitialState: notif?.matchNotifications ?? false,
                  onChange: (isEnable) =>
                      patch(infoWithOverride(matchNotifications: isEnable)),
                ),
                addVerticalSpacing(15),
                NotificationItemBox(
                  label: "Likes",
                  switchInitialState: notif?.likesNotifications ?? false,
                  onChange: (isEnable) =>
                      patch(infoWithOverride(likesNotifications: isEnable)),
                ),
                addVerticalSpacing(15),
                NotificationItemBox(
                  label: "Special offers",
                  switchInitialState: notif?.specialOfferNotifications ?? false,
                  onChange: (isEnable) => patch(
                      infoWithOverride(specialOfferNotifications: isEnable)),
                ),
                addVerticalSpacing(15),
                NotificationItemBox(
                  label: "App update",
                  switchInitialState: notif?.appUpdateNotifications ?? false,
                  onChange: (isEnable) =>
                      patch(infoWithOverride(appUpdateNotifications: isEnable)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
