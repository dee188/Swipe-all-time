import 'package:flutter/material.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';
import '../../../authentication/views/widgets/themed_image_render.dart';

class VerificationItemBox extends StatelessWidget {
  final String svgPath, title, subTitle;
  final Function()? onTapped;
  const VerificationItemBox({
    super.key,
    required this.svgPath,
    required this.title,
    required this.subTitle,
    this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 3,
          vertical: 10,
        ),
        child: Row(children: [
          Expanded(
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: HexColor("#F1E4FA"),
                child: IconBuilder(
                  iconPath: svgPath,
                ),
              ),
              addHorizontalSpacing(
                AppSpacing.small,
              ),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CustomText(
                        text: title,
                        weight: FontWeight.w500,
                        color: ThemeColors.textBlackColor,
                        size: 16,
                      ),
                      addVerticalSpacing(AppSpacing.xSmall),
                      CustomText(
                        text: subTitle,
                        color: ThemeColors.textGreyColor,
                        size: 16,
                      ),
                    ]),
              )
            ]),
          ),
          addHorizontalSpacing(AppSpacing.medium),
          Icon(
            Icons.arrow_forward_ios_rounded,
            color: context.textGreyColor,
          ),
        ]),
      ),
    );
  }
}
