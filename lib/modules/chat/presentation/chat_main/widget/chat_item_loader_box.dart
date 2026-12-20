import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class ChatItemLoaderBox extends ConsumerWidget {
  const ChatItemLoaderBox({
    super.key,
    required this.fullName,
    required this.lastMessage,
    required this.time,
    required this.avatarFileId,
    this.unread = false,
  });

  final String fullName;
  final String lastMessage;
  final DateTime time;
  final String avatarFileId;
  final bool unread;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemHeight = context.isSmallDevice ? 80.0 : 100.0;

    final previewStyle = TextStyle(
      fontSize: 14.sp,
      color: HexColor(context.isDarkMode ? "#E0D5E8" : "#22172A")
          .withValues(alpha: .7),
      fontFamily: "Lato",
      overflow: TextOverflow.ellipsis,
    );

    final avatarUrl = HelperFunctions.getFileUrl(
      fileId: avatarFileId,
      bucketId: ApiConstants.profileBucketId,
    );

    return Column(
      children: [
        Container(
          height: itemHeight,
          width: 1.sw,
          color: Colors.transparent,
          padding: EdgeInsets.symmetric(
            horizontal: Constants.pageHorizontalPadding,
          ),
          alignment: Alignment.center,
          child: Row(
            children: [
              // Avatar
              ProfileImageBuilder(
                imageUrl: avatarUrl,
                radius: 28.r,
              ),
              addHorizontalSpacing(AppSpacing.medium),

              // Name + preview
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CustomText(
                      text: fullName,
                      maxLines: 1,
                      size: 18.sp,
                      weight: FontWeight.w700,
                      overflow: TextOverflow.ellipsis,
                      color: context.blackColor,
                      fontFamily: "Lato",
                    ),
                    4.verticalSpace,
                    Text(
                      lastMessage,
                      maxLines: 1,
                      style: previewStyle,
                    ),
                  ],
                ),
              ),

              addHorizontalSpacing(AppSpacing.large),

              // Unread dot + time
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Purple unread dot like the mock
                  SizedBox(
                    height: 16.h,
                    width: 16.h,
                    child: AnimatedOpacity(
                      opacity: unread ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 150),
                      child: Container(
                        decoration: const BoxDecoration(
                          color: Color(0xFFB388FF), // lavender/purple dot
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  8.verticalSpace,
                  CustomText(
                    text:
                        DateFormat("HH:mm").format(time), // 09:18, 12:44, etc.
                    size: 12.sp,
                    weight: FontWeight.w500,
                    color: HexColor("#9EA3AE"),
                    fontFamily: "Lato",
                  ),
                ],
              ),
            ],
          ),
        ),

        // Divider indented to align with text (not under avatar)
        Padding(
          padding: EdgeInsets.only(
            left: Constants.pageHorizontalPadding + 56.w + AppSpacing.medium,
            right: Constants.pageHorizontalPadding,
          ),
          child: Divider(
            height: 0,
            thickness: 1,
            color: HexColor("#EDEDED"),
          ),
        ),
      ],
    );
  }
}
