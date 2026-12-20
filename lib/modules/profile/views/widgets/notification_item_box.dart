import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';

class NotificationItemBox extends StatelessWidget {
  final Function(bool)? onChange;
  final Function()? onTapped;
  final String label;
  final int? maxLines;
  final bool isArrow;
  final bool isToggle;
  final bool isLocked;
  final bool isLoading;
  final bool? switchInitialState;
  final String? description;

  const NotificationItemBox({
    super.key,
    this.onChange,
    this.onTapped,
    required this.label,
    this.isArrow = false,
    this.isToggle = false,
    this.isLocked = false,
    this.isLoading = false,
    this.switchInitialState = false,
    this.description,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapped,
      child: Container(
        color: Colors.transparent,
        constraints: const BoxConstraints(minHeight: 36),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildLabelAndDescription(context),
            if (!isLoading) ...[
              addHorizontalSpacing(AppSpacing.xLarge),
              _buildTrailingWidgets(context),
            ],
          ],
        ),
      ),
    );
  }

  /// Builds the label and optional description
  Widget _buildLabelAndDescription(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: label,
            size: 16,
            weight: FontWeight.w500,
            color: context.blackColor,
          ),
          if (description != null) ...[
            addVerticalSpacing(5),
            CustomText(
              text: description!,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              color: HexColor("#747474"),
            ),
          ],
        ],
      ),
    );
  }

  /// Builds the trailing icons (lock, arrow, toggle)
  Widget _buildTrailingWidgets(BuildContext context) {
    if (isLocked) {
      return SvgPicture.asset(AppImage.lockIcon);
    }

    // Collect widgets to show (arrow, toggle, etc.)
    final List<Widget> trailingWidgets = [];

    if (isArrow) {
      trailingWidgets.add(
        Icon(
          Icons.arrow_forward_ios_rounded,
          size: 20,
          color: context.textGreyColor,
        ),
      );
    }

    if (isToggle) {
      if (trailingWidgets.isNotEmpty) {
        trailingWidgets.add(addHorizontalSpacing(AppSpacing.medium));
      }
      trailingWidgets.add(
        CustomSwitch(
          onChange: onChange ?? (val) {},
          initialState: switchInitialState ?? false,
        ),
      );
    }

    // If none are true, return empty space
    if (trailingWidgets.isEmpty) {
      return const SizedBox.shrink();
    }

    // If multiple widgets, wrap them in a Row
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: trailingWidgets,
    );
  }
}
