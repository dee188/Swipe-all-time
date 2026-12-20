import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../../config/theme/app_theme.dart';
import '../../../../../core/image_handler/swipe_image_render.dart';
import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';
import '../../../domain/chat_local.dart';

class ChatSwipeItemBox extends ConsumerWidget {
  const ChatSwipeItemBox({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () {
        ref
            .read(
              localChatProvider.notifier,
            )
            .openSwipedUserDialog(context);
      },
      child: Container(
        height: HelperFunctions.isTabletDevice(context)
            ? 70.h
            : context.isSmallDevice
                ? 70
                : 80,
        width: double.infinity,
        color: Colors.transparent,
        padding: EdgeInsets.symmetric(
          horizontal: Constants.pageHorizontalPadding,
        ),
        alignment: Alignment.center,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Stack(
            children: [
              Container(
                height: 56,
                width: 56,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(100),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(100),
                  child: SwipeImageWidget(
                    imageUrl: HelperFunctions.getRandomImageUrl(),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: CircleAvatar(
                  radius: 7.5,
                  backgroundColor: ThemeColors.redLightColor,
                ),
              ),
            ],
          ),
          addHorizontalSpacing(AppSpacing.medium),
          Expanded(
            child: Row(children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      addVerticalSpacing(2),
                      CustomText(
                        text: "Racheal 🫰🏻",
                        weight: FontWeight.w600,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        size: HelperFunctions.isTabletDevice(context) ? 13 : 18,
                        color: context.blackColor,
                        fontFamily: "Lato",
                      ),
                      CustomText(
                        text: "Recently active.",
                        color: HexColor(
                            context.isDarkMode ? "#E0D5E8" : "#6C727F"),
                        maxLines: 1,
                        size: HelperFunctions.isTabletDevice(context) ? 12 : 14,
                        overflow: TextOverflow.ellipsis,
                        fontFamily: "Lato",
                      ),
                    ]),
              ),
              addHorizontalSpacing(AppSpacing.xLarge),
              Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Container(
                      height: 23.h,
                      alignment: Alignment.center,
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(32),
                        color: HexColor("#BC16F6"),
                      ),
                      child: CustomText(
                        text: "Your Turn",
                        maxLines: 1,
                        size: HelperFunctions.isTabletDevice(context) ? 10 : 13,
                        color: context.whiteColor,
                        fontFamily: "Lato",
                      ),
                    ),
                  ]),
            ]),
          ),
        ]),
      ),
    );
  }
}
