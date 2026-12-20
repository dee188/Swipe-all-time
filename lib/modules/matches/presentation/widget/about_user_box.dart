import 'package:flutter/material.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';

class AboutUserBox extends StatelessWidget {
  final String bioMessage;
  const AboutUserBox({
    super.key,
    required this.bioMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: "About me",
          color: context.textBlackColor,
          fontFamily: "Lato",
          weight: FontWeight.w500,
          size: 18,
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomText(
              text: bioMessage,
              color: context.textGreyColor,
              fontFamily: "Lato",
              size: 16,
              isItalic: true,
              weight: FontWeight.w500,
              letterSpacing: 0,
            ),
          ],
        ),
      ],
    );
  }
}
