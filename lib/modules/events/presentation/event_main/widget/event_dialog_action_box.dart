import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/route/app_router.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

class EventDialogActionsBox extends HookConsumerWidget {
  const EventDialogActionsBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      height: context.deviceHeight,
      width: context.deviceWidth,
      color: context.whiteColor.withValues(alpha: 0.45),
      padding: EdgeInsets.only(
        right: Constants.pageHorizontalPadding,
        bottom: 135,
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
        Column(children: [
          EventActionItem(
            label: "Manage Event",
            svgPath: AppImage.ticketIcon,
            onTapped: () {
              Get.back();
              Get.toNamed(
                Routes.manageEventScreen,
              );
            },
          ),
          addVerticalSpacing(AppSpacing.large),
          EventActionItem(
            label: "Create Event",
            svgPath: AppImage.addIcon,
            onTapped: () {
              Get.back();
              Get.toNamed(
                Routes.createEventScreen,
              );
            },
          ),
          addVerticalSpacing(AppSpacing.large),
          EventActionItem(
            label: "Calendar",
            svgPath: AppImage.calendarIcon,
            onTapped: () {
              Get.back();
              Get.toNamed(
                Routes.schedulingEventScreen,
              );
            },
          ),
        ])
      ]),
    );
  }
}

class EventActionItem extends StatelessWidget {
  final String svgPath, label;
  final VoidCallback onTapped;
  const EventActionItem({
    super.key,
    required this.svgPath,
    required this.label,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        color: Colors.transparent,
        child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
          CustomText(
            text: label,
            weight: FontWeight.w500,
            size: HelperFunctions.isTabletDevice(context) ? 12 : 18,
            color: context.blackColor,
          ),
          addHorizontalSpacing(AppSpacing.medium),
          CircleAvatar(
            radius: 36,
            backgroundColor: context.secondaryColor,
            child: IconBuilder(
              iconPath: svgPath,
              size: HelperFunctions.isTabletDevice(context) ? 20 : 38.89,
              color: context.primaryColor,
            ),
          ),
        ]),
      ),
    );
  }
}
