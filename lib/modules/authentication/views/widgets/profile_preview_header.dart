import 'package:flutter/material.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/widget/core_widget_exporter.dart';

class ProfilePreviewSubHeader extends StatelessWidget {
  final String label;
  const ProfilePreviewSubHeader({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return CustomText(
      text: label,
      color: context.textBlackColor,
      size: 16,
      weight: FontWeight.w500,
      fontFamily: "Lato",
    );
  }
}
