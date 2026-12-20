import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/model/onboarding/prompt_model_response.dart';
import 'package:swipe/modules/authentication/domain/view_model/prompt_provider.dart';
import 'package:swipe/modules/authentication/domain/view_model/notifier/profile_provider.dart';
import 'package:swipe/modules/authentication/views/widgets/auth_profile_widget_exporter.dart';
import 'package:swipe/modules/profile/views/components/account_item_session_box.dart';
import 'package:swipe/modules/profile/views/widgets/notification_item_box.dart';

class ProfilePromptsBoxBuilder extends ConsumerWidget {
  const ProfilePromptsBoxBuilder({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prompts = ref.watch(promptsProvider);
    final docs = prompts.documents ?? const <PromptDocument>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ProfilePreviewSubHeader(label: "Prompts"),
        addVerticalSpacing(AppSpacing.small),
        CustomText(
          text:
              "You are required to answer at least one prompt in each section",
          color: context.ashColor,
          size: 16.sp,
          fontFamily: "Lato",
          letterHeight: 1.2,
        ),
        addVerticalSpacing(AppSpacing.medium),
        ...profileKnowOthers.keys.map(
          (label) => AccountItemSessionBox(
            backgroundColor:
                context.isDarkMode ? context.buttonTextColor : null,
            children: [
              NotificationItemBox(
                label: label,
                isArrow: true,
                description: docs.isEmpty ? null : _sectionPreview(label, docs),
                onTapped: () {
                  ref
                      .read(profileNotifierProvider.notifier)
                      .showOthersBottomSheet(label);
                },
              ),
            ],
          ).paddingOnly(bottom: AppSpacing.small),
        ),
      ],
    );
  }

  String _sectionPreview(String section, List<PromptDocument> docs) {
    final inSection =
        docs.where((d) => (d.section ?? '').trim() == section.trim()).toList();
    if (inSection.isEmpty) return "Not answered";
    final answered = inSection
        .where((d) => (d.promptAnswer ?? '').trim().isNotEmpty)
        .toList();
    if (answered.isEmpty) return "Not answered";
    final ans = answered.first.promptAnswer!.trim();
    return ans.length <= 80 ? ans : "${ans.substring(0, 80)}…";
  }
}
