import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/views/widgets/themed_image_render.dart';

class VerificationStatusBox extends StatelessWidget {
  final String? status;
  const VerificationStatusBox({
    super.key,
    this.status,
  });

  @override
  Widget build(BuildContext context) {
    final isVerified = status != null && status != "Unverified";
    String iconPath =
        isVerified ? AppImage.greenCheckMarkBadgeIcon : AppImage.unverifiedIcon;
    return Row(
      children: [
        IconBuilder(
          iconPath: iconPath,
          noColor: isVerified,
          color: ThemeColors.redColor,
          size: 25.sp,
        ),
        addHorizontalSpacing(2),
        CustomText(
          text: status ?? "Unverified",
          color: context.blackColor,
          fontFamily: "Lato",
        ),
      ],
    );
  }
}
