import 'package:flutter/material.dart';
import 'package:swipe/core/widget/spacer.dart';

import '../../config/theme/app_theme.dart';
import 'swipe_button.dart';

class SwipeBottomStackButton extends StatelessWidget {
  final String label;
  final bool? loading;
  final Function onClick;
  final bool isClickable;

  const SwipeBottomStackButton({
    super.key,
    this.loading = false,
    required this.label,
    required this.onClick,
    required this.isClickable,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SwipeButton(
          width: 200,
          text: label,
          textColor: context.buttonTextColor,
          textFontWeight: FontWeight.w600,
          loading: loading, // <- Pass the loading state here
          onClick: isClickable ? () => onClick() : null,
        ),
        addVerticalSpacing(20),
      ],
    );
  }
}
