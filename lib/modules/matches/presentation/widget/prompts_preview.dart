import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/model/onboarding/prompt_model_response.dart';

class PromptPreviewBox extends StatelessWidget {
  final List<PromptDocument> prompts;
  const PromptPreviewBox({
    super.key,
    required this.prompts,
  });

  @override
  Widget build(BuildContext context) {
    if (prompts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: 'Prompts',
          color: context.textBlackColor,
          weight: FontWeight.w600,
          size: 18,
        ),
        addVerticalSpacing(AppSpacing.small),
        Column(
          children: prompts.map((p) {
            final ans = (p.promptAnswer ?? "").trim();
            if (ans.isEmpty) return const SizedBox.shrink();

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.whiteColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: context.borderColor.withValues(alpha: .3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomText(
                    text: p.promptQuestion ?? "Prompt",
                    color: context.textGreyColor,
                    weight: FontWeight.w500,
                    size: 14,
                    isItalic: true,
                  ),
                  addVerticalSpacing(AppSpacing.small),
                  CustomText(
                    text: ans,
                    color: context.textBlackColor,
                    weight: FontWeight.w500,
                    size: 16,
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class ProfilePreviewBox extends StatelessWidget {
  final String title;
  final List<Map<String, String>> prompts;

  const ProfilePreviewBox({
    super.key,
    required this.title,
    required this.prompts,
  });

  @override
  Widget build(BuildContext context) {
    // Clean + filter empty text items
    final cleanPrompts =
        prompts.where((p) => (p['text']?.trim().isNotEmpty ?? false)).toList();

    if (cleanPrompts.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🏷️ Section title
        CustomText(
          text: title,
          color: context.textBlackColor,
          weight: FontWeight.w600,
          size: 18.sp,
        ),
        addVerticalSpacing(AppSpacing.small),

        // 🧩 Chips wrap
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: cleanPrompts.map((p) {
            final text = p['text'] ?? '';

            return Container(
              padding: EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 8.h,
              ),
              decoration: BoxDecoration(
                color: context.whiteColor,
                borderRadius: BorderRadius.circular(45.r),
                border: Border.all(
                  width: 1.w,
                  color: context.border2Color.withValues(alpha: .2),
                ),
              ),
              child: CustomText(
                text: text,
                size: 12.sp,
                maxLines: 1,
                weight: FontWeight.w500,
                overflow: TextOverflow.clip,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
