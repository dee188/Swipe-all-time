import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/custom_text.dart' show CustomText;
import '../../../../core/widget/spacer.dart';

/// Model class for a single FAQ item
class FaqItem {
  final String title;
  final List<String> content;

  const FaqItem({
    required this.title,
    required this.content,
  });
}

/// A reusable FAQ widget that can be used anywhere in the app
class FaqBox extends HookConsumerWidget {
  /// List of FAQ items to display
  final List<FaqItem> faqItems;

  /// Optional background color for the FAQ box
  final Color? backgroundColor;

  /// Optional padding for the FAQ box
  final EdgeInsetsGeometry? boxPadding;

  /// Optional styling for the FAQ titles
  final TextStyle? titleStyle;

  /// Optional styling for the FAQ content
  final TextStyle? contentStyle;

  /// Optional spacing between FAQ items
  final double itemSpacing;

  /// Optional icon size for the expand/collapse icons
  final double iconSize;

  const FaqBox({
    super.key,
    required this.faqItems,
    this.backgroundColor,
    this.boxPadding,
    this.titleStyle,
    this.contentStyle,
    this.itemSpacing = 16.0,
    this.iconSize = 20.0,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Create a list of ValueNotifier<bool> for each FAQ item
    final expandedStates = List.generate(
      faqItems.length,
      (_) => useState(false),
    );

    final defaultTitleStyle = TextStyle(
      fontWeight: FontWeight.w500,
      fontSize: 16,
      color: Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black,
    );

    final defaultContentStyle = TextStyle(
      fontWeight: FontWeight.normal,
      fontSize: 15,
      color: Theme.of(context).textTheme.bodyMedium?.color ?? Colors.black54,
    );

    return Container(
      width: double.infinity,
      color: backgroundColor,
      padding: boxPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Build each FAQ item dynamically
          for (int i = 0; i < faqItems.length; i++) ...[
            if (i > 0) SizedBox(height: itemSpacing),
            _buildToggleSection(
              title: faqItems[i].title,
              context: context,
              isExpanded: expandedStates[i].value,
              onTap: () => expandedStates[i].value = !expandedStates[i].value,
              content: _buildInstructions(
                context,
                faqItems[i].content,
                contentStyle ?? defaultContentStyle,
              ),
              titleStyle: titleStyle ?? defaultTitleStyle,
              iconSize: iconSize,
            ),
            if (i < faqItems.length - 1)
              CustomDivider().paddingOnly(top: AppSpacing.medium),
          ],
        ],
      ),
    );
  }

  Widget _buildToggleSection({
    required String title,
    required BuildContext context,
    required bool isExpanded,
    required VoidCallback onTap,
    required List<Widget> content,
    required TextStyle titleStyle,
    required double iconSize,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            color: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: CustomText(
                    text: title,
                    weight: FontWeight.w500,
                    size: 16,
                    color: context.blackColor,
                  ),
                ),
                Icon(
                  isExpanded
                      ? Icons.keyboard_arrow_up_outlined
                      : Icons.keyboard_arrow_down_outlined,
                  color: context.ashColor.withValues(alpha: 0.6),
                  size: iconSize,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded && content.isNotEmpty) ...[
          const SizedBox(height: 10),
          ...content,
        ]
      ],
    );
  }

  // Single method to handle instructions for all FAQ items
  List<Widget> _buildInstructions(
    BuildContext context,
    List<String> instructions,
    TextStyle contentStyle,
  ) {
    return instructions
        .map((text) => Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: CustomText(
                text: text,
                color: context.ashColor,
                fontFamily: "Alata",
                size: 15,
              ),
            ))
        .toList();
  }
}
