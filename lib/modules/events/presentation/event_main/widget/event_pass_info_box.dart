import 'package:flutter/material.dart';
import '../../../../../config/theme/app_theme.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';

class DividerDesign extends StatelessWidget {
  const DividerDesign({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: -25,
      right: -25,
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: context.backgroundColor,
        ),
        Expanded(
          child: CustomText(
            text:
                "- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -",
            maxLines: 1,
            weight: FontWeight.w700,
            color: context.blackColor,
          ),
        ),
        CircleAvatar(
          radius: 25,
          backgroundColor: context.backgroundColor,
        ),
      ]),
    );
  }
}

class EventPassInfoBox extends StatelessWidget {
  final String label, value;
  const EventPassInfoBox({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      CustomText(
        text: label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        fontFamily: "Lato",
        color: context.ashColor,
      ),
      addVerticalSpacing(AppSpacing.small),
      CustomText(
        text: value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        fontFamily: "Lato",
        color: context.blackColor,
      ),
    ]);
  }
}
