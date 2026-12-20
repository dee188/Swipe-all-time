import 'package:flutter/material.dart';
import '../../config/theme/app_theme.dart';
import '../utils/core_utils_exporter.dart';

import 'custom_text.dart';
import 'spacer.dart';

class OrDividerLine extends StatelessWidget {
  final Color? textColor;
  const OrDividerLine({
    super.key,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      Expanded(
        child: Divider(
          height: 0,
          thickness: 1,
          color: context.dividerColor,
        ),
      ),
      addHorizontalSpacing(5),
      CustomText(
        text: "Or",
        color: textColor ?? context.textWhiteColor,
        size: HelperFunctions.getItemSize(
          14,
          2,
        ),
      ),
      addHorizontalSpacing(5),
      Expanded(
        child: Divider(
          height: 0,
          thickness: 1,
          color: context.dividerColor,
        ),
      ),
    ]);
  }
}
