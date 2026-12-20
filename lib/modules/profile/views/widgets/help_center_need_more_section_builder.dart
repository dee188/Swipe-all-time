import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/endpoints.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../authentication/views/widgets/themed_image_render.dart';

class HelpCenterNeedMoreHelpSection extends ConsumerWidget {
  const HelpCenterNeedMoreHelpSection({
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    bool isTablet = HelperFunctions.isTabletDevice(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CustomText(
        text: "Need more help?",
        size: isTablet ? 13 : 16,
        color: context.blackColor,
        fontFamily: "Lato",
      ),
      addVerticalSpacing(AppSpacing.medium),
      Container(
        padding: EdgeInsets.all(AppSpacing.large),
        width: double.infinity,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              width: 1,
              color: context.greyColor,
            )),
        child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
          CircleAvatar(
            radius: 31.5,
            backgroundColor: context.secondaryColor.withValues(
              alpha: .2,
            ),
            child: IconBuilder(
              iconPath: AppImage.questionMarkIcon,
              noColor: true,
            ),
          ),
          addVerticalSpacing(AppSpacing.medium),
          SizedBox(
            width: 280.w,
            child: CustomText(
              text:
                  "For further assistance, contact Swipe Support through the app or email us at ",
              isCenter: true,
              size: isTablet ? 12 : 16,
              fontFamily: "Lato",
            ),
          ),
          addVerticalSpacing(AppSpacing.medium),
          CustomTextButton(
            text: Endpoints.supportEmail,
            weight: FontWeight.w600,
            color: HexColor("#BC16F6"),
            fontFamily: "Lato",
            onClick: () {
              HelperFunctions.sendMail(
                to: Endpoints.supportEmail,
                subject: "Swipe Help center Request",
              );
            },
          ),
        ]),
      )
    ]);
  }
}
