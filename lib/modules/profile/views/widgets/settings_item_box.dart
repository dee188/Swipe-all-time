import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/core_widget_exporter.dart';
import '../../../../core/widget/spacer.dart';

class SettingsItemBox extends StatelessWidget {
  final Function(bool)? onChange;
  final Function()? onTapped;
  final String label;
  final int? maxLines;
  final bool isArrow, isLoading;
  final Widget? customTail;
  final bool isLocked;
  final bool? switchInitialState;
  final String? description;

  const SettingsItemBox({
    super.key,
    this.onChange,
    this.onTapped,
    required this.label,
    this.isArrow = false,
    this.isLocked = false,
    this.isLoading = false,
    this.switchInitialState = false,
    this.description,
    this.customTail,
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
            addHorizontalSpacing(AppSpacing.large),
            if (!isLoading) ...[
              customTail ??
                  _buildTrailingWidget(
                    context,
                    switchState: switchInitialState,
                  ),
            ],
          ],
        ),
      ),
    );
  }

  /// Builds the label and description section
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

  /// Builds the trailing widget (lock icon, arrow, or switch)
  Widget _buildTrailingWidget(BuildContext context, {bool? switchState}) {
    if (isLocked) {
      return SvgPicture.asset(AppImage.lockIcon);
    } else if (isArrow) {
      return Icon(
        Icons.arrow_forward_ios_rounded,
        size: 20,
        color: context.textGreyColor,
      );
    } else {
      return CustomSwitch(
        onChange: onChange!,
        initialState: switchState ?? false,
      );
    }
  }
}
