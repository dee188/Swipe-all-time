import 'package:flutter/material.dart';
import '../../../../../config/theme/app_theme.dart';
import '../../../../../core/utils/core_utils_exporter.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';
import 'events_widget_exporter.dart';

class SearchFocusedStateBox extends StatelessWidget {
  const SearchFocusedStateBox({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      SearchTabBarBuilder(),
      addVerticalSpacing(AppSpacing.small),
      Column(children: [
        addVerticalSpacing(AppSpacing.medium),
        Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomText(
                text: "Search history",
                fontFamily: "Lato",
                size: 16,
                color: context.blackColor,
                weight: FontWeight.w600,
              ),
              CustomTextButton(
                text: "Clear all",
                fontFamily: "Lato",
                textSize: 12,
                color: HexColor("#667185"),
              ),
            ]),
        addVerticalSpacing(AppSpacing.medium),
        Wrap(
          spacing: 14,
          runSpacing: 14,
          children: List.generate(
            4,
            (index) => InterestItemBox(),
          ),
        ),
      ])
    ]);
  }
}

class InterestItemBox extends StatelessWidget {
  const InterestItemBox({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
            height: 43,
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(33),
              color: context.whiteColor,
              border: Border.all(
                color: context.borderColor,
                width: 1,
              ),
            ),
            child: CustomText(
              text: "Comedy  🎭",
              letterSpacing: .5,
              fontFamily: "Lato",
            )),
      ],
    );
  }
}
