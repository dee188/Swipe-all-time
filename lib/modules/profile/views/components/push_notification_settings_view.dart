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

import 'account_widgets_exporter.dart';

class NotificationSettingsView extends ConsumerWidget {
  const NotificationSettingsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(profileViewModelProvider);
    final vm = ref.read(profileViewModelProvider.notifier);

    final notif = (state.notificationSettingsModel?.data?.isNotEmpty ?? false)
        ? state.notificationSettingsModel!.data!.first
        : null;

    // Snapshot of current (correct mapping)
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

    // Helper: clone with overrides
    NotificationInfo cloneWith({
      bool? turnOnAll,
      bool? turnOffAll,
      bool? event,
      bool? chat,
      bool? match,
      bool? likes,
      bool? offers,
      bool? updates,
    }) {
      final base = infoFromCurrent();
      return NotificationInfo(
        turnOnAllNotifications: turnOnAll ?? base.turnOnAllNotifications,
        turnOffAllNotifications: turnOffAll ?? base.turnOffAllNotifications,
        eventNotifications: event ?? base.eventNotifications,
        chatNotifications: chat ?? base.chatNotifications,
        matchNotifications: match ?? base.matchNotifications,
        likesNotifications: likes ?? base.likesNotifications,
        specialOfferNotifications: offers ?? base.specialOfferNotifications,
        appUpdateNotifications: updates ?? base.appUpdateNotifications,
      );
    }

    // --- MASTERS ---

    // ✅ Enable All is now a hard master: it toggles EVERY field to its state.
    NotificationInfo applyEnableAll(bool value) {
      return NotificationInfo(
        turnOnAllNotifications: value,
        turnOffAllNotifications: !value, // keep them mutually exclusive
        eventNotifications: value,
        chatNotifications: value,
        matchNotifications: value,
        likesNotifications: value,
        specialOfferNotifications: value,
        appUpdateNotifications: value,
      );
    }

    // Mute All remains a hard master for OFF (all false) and exclusivity
    NotificationInfo applyMuteAll(bool value) {
      if (value) {
        return NotificationInfo(
          turnOnAllNotifications: false,
          turnOffAllNotifications: true,
          eventNotifications: false,
          chatNotifications: false,
          matchNotifications: false,
          likesNotifications: false,
          specialOfferNotifications: false,
          appUpdateNotifications: false,
        );
      } else {
        // Turning mute off does not auto-enable categories; keep current categories
        return cloneWith(turnOffAll: false);
      }
    }

    // Single category change: recompute masters from categories
    NotificationInfo applySingleCategory({
      required String key,
      required bool value,
    }) {
      final updated = cloneWith(
        event: key == 'event' ? value : null,
        chat: key == 'chat' ? value : null,
        match: key == 'match' ? value : null,
        likes: key == 'likes' ? value : null,
        offers: key == 'offers' ? value : null,
        updates: key == 'updates' ? value : null,
      );

      final allOn = (updated.eventNotifications ?? false) &&
          (updated.chatNotifications ?? false) &&
          (updated.matchNotifications ?? false) &&
          (updated.likesNotifications ?? false) &&
          (updated.specialOfferNotifications ?? false) &&
          (updated.appUpdateNotifications ?? false);

      final allOff = !(updated.eventNotifications ?? false) &&
          !(updated.chatNotifications ?? false) &&
          !(updated.matchNotifications ?? false) &&
          !(updated.likesNotifications ?? false) &&
          !(updated.specialOfferNotifications ?? false) &&
          !(updated.appUpdateNotifications ?? false);

      return NotificationInfo(
        turnOnAllNotifications: allOn,
        turnOffAllNotifications: allOff,
        eventNotifications: updated.eventNotifications ?? false,
        chatNotifications: updated.chatNotifications ?? false,
        matchNotifications: updated.matchNotifications ?? false,
        likesNotifications: updated.likesNotifications ?? false,
        specialOfferNotifications: updated.specialOfferNotifications ?? false,
        appUpdateNotifications: updated.appUpdateNotifications ?? false,
      );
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
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            PageHeaderText(label: "Push Notification"),
            addVerticalSpacing(10),
            CustomText(
              text: "All Notifications",
              size: 16.sp,
              weight: FontWeight.w500,
              color: context.blackColor,
            ),
            addVerticalSpacing(10),
            AccountItemSessionBox(
              children: [
                _NotificationTile(
                  title: "Enable All Notifications",
                  subtitle:
                      "By having this disabled, you may miss a connection.",
                  value: notif?.turnOnAllNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(applyEnableAll(val)),
                ),
                SizedBox(height: 10.h),
                _NotificationTile(
                  title: "Mute all Notifications",
                  subtitle: "Enable notifications to mute.",
                  value: notif?.turnOffAllNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(applyMuteAll(val)),
                ),
              ],
            ),
            SizedBox(height: 20.h),
            CustomText(
              text: "All Notifications",
              size: 16.sp,
              weight: FontWeight.w500,
              color: context.blackColor,
            ),
            addVerticalSpacing(10),
            AccountItemSessionBox(
              children: [
                _NotificationTile(
                  title: "Event",
                  value: notif?.eventNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(
                    applySingleCategory(key: 'event', value: val),
                  ),
                ),
                _NotificationTile(
                  title: "Chat",
                  value: notif?.chatNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(
                    applySingleCategory(key: 'chat', value: val),
                  ),
                ),
                _NotificationTile(
                  title: "Match",
                  value: notif?.matchNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(
                    applySingleCategory(key: 'match', value: val),
                  ),
                ),
                _NotificationTile(
                  title: "Likes",
                  value: notif?.likesNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(
                    applySingleCategory(key: 'likes', value: val),
                  ),
                ),
                _NotificationTile(
                  title: "Special offers",
                  value: notif?.specialOfferNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(
                    applySingleCategory(key: 'offers', value: val),
                  ),
                ),
                _NotificationTile(
                  title: "App update",
                  value: notif?.appUpdateNotifications ?? false,
                  onChanged: (val) => vm.toggleAndSync(
                    applySingleCategory(key: 'updates', value: val),
                  ),
                ),
              ],
            ),
            SizedBox(height: 30.h),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotificationTile({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 0.w),
      title: CustomText(
        text: title,
        size: 16.sp,
        weight: FontWeight.w500,
        color: context.blackColor,
      ),
      subtitle: subtitle != null
          ? CustomText(
              text: subtitle!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              color: HexColor("#747474"),
            )
          : null,
      trailing: Switch(
        value: value,
        activeTrackColor:
            context.isDarkMode ? context.secondaryColor : HexColor("#BC16F6"),
        inactiveTrackColor:
            context.isDarkMode ? HexColor("#303233") : context.greyColor,
        activeThumbColor: context.whiteColor,
        onChanged: onChanged,
      ),
    );
  }
}
