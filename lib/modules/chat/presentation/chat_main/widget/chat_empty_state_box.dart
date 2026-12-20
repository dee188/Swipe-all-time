import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

class ChatRoomEmptyStateBox extends StatelessWidget {
  const ChatRoomEmptyStateBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        addVerticalSpacing(AppSpacing.xxLarge),
        IconBuilder(
          iconPath: AppImage.emptyChatIcon,
          size: 140,
        ),
        addVerticalSpacing(AppSpacing.small),
        CustomText(
          text: "No message yet",
          size: 16,
          weight: FontWeight.w600,
        ),
        addVerticalSpacing(AppSpacing.small),
        SizedBox(
          width: 244.w,
          child: CustomText(
            text:
                "You don’t have any message yet. Start a conversation with someone.",
            size: 13,
            isCenter: true,
            color: context.textGreyColor,
          ),
        ),
      ],
    );
  }
}
