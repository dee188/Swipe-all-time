import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/profile/views/components/account_item_session_box.dart'
    show AccountItemSessionBox;

import '../../../../config/theme/app_theme.dart';
import 'faq_box.dart';

final technicalSupportFaqs = [
  const FaqItem(
    title: "I can’t log in. What should I do?",
    content: [
      "Try resetting your password or updating the app. If issues persist, contact support.",
    ],
  ),
  const FaqItem(
    title: "My app is crashing. How do I fix it?",
    content: [],
  ),
];

class TechnicalSupportFaqBox extends HookConsumerWidget {
  const TechnicalSupportFaqBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AccountItemSessionBox(
        backgroundColor: context.buttonTextColor,
        boxPadding: EdgeInsets.zero,
        children: [
          FaqBox(
            faqItems: technicalSupportFaqs,
            itemSpacing: 16,
            boxPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ]);
  }
}
