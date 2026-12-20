import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/profile/views/components/account_item_session_box.dart'
    show AccountItemSessionBox;

import '../../../../config/theme/app_theme.dart';
import 'faq_box.dart';

final eventGoalsFaqs = [
  const FaqItem(
    title: "How do I join an event?",
    content: [
      "Check the Events Tab, RSVP, and attend verified meetups.",
    ],
  ),
  const FaqItem(
    title: "How do goals work?",
    content: [],
  ),
];

class EventGoalsFaqBox extends HookConsumerWidget {
  const EventGoalsFaqBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AccountItemSessionBox(
        backgroundColor: context.buttonTextColor,
        boxPadding: EdgeInsets.zero,
        children: [
          FaqBox(
            faqItems: eventGoalsFaqs,
            itemSpacing: 16,
            boxPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ]);
  }
}
