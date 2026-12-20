import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../config/theme/app_theme.dart';
import 'package:swipe/modules/profile/views/components/account_item_session_box.dart'
    show AccountItemSessionBox;

import 'faq_box.dart';

final safetySecurityFaqs = [
  const FaqItem(
    title: "How do I report a user?",
    content: [
      "Tap the three dots on their profile and select Report for inappropriate behavior.",
    ],
  ),
  const FaqItem(
    title: "How do I block someone?",
    content: [],
  ),
  const FaqItem(
    title: "How does Swipe ensure safety?",
    content: [],
  ),
  const FaqItem(
    title: "How do I cancel my subscription?",
    content: [],
  ),
];

class SafetySecurityFaqBox extends HookConsumerWidget {
  const SafetySecurityFaqBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AccountItemSessionBox(
        backgroundColor: context.buttonTextColor,
        boxPadding: EdgeInsets.zero,
        children: [
          FaqBox(
            faqItems: safetySecurityFaqs,
            itemSpacing: 16,
            boxPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ]);
  }
}
