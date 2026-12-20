import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../../../config/theme/app_theme.dart';
import 'package:swipe/modules/profile/views/components/account_item_session_box.dart'
    show AccountItemSessionBox;

import 'faq_box.dart';

final swipePremiumFaqs = [
  const FaqItem(
    title: "What do I get with Swipe Premium?",
    content: [
      "🔹 See who likes you",
      "🔹 Unlimited swipes",
      "🔹 Super Likes & Boosts",
      "🔹 Priority matching"
    ],
  )
];

class SwipePremiumFaqBox extends HookConsumerWidget {
  const SwipePremiumFaqBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AccountItemSessionBox(
        backgroundColor: context.buttonTextColor,
        boxPadding: EdgeInsets.zero,
        children: [
          FaqBox(
            faqItems: swipePremiumFaqs,
            itemSpacing: 16,
            boxPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ]);
  }
}
