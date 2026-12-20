import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/modules/profile/views/components/account_item_session_box.dart'
    show AccountItemSessionBox;

import '../../../../config/theme/app_theme.dart';
import 'faq_box.dart';

final getStartedFaqs = [
  const FaqItem(
    title: "How do I create an account?",
    content: [
      "Sign up with your phone number, email, or social media. Set up your profile with photos, a bio, and preferences.",
    ],
  ),
  const FaqItem(
    title: "How do I edit my profile?",
    content: [
      "Go to Profile > Edit Profile to update your photos, bio, and preferences.",
    ],
  ),
  const FaqItem(
    title: "How does matching work?",
    content: [
      "Our algorithm matches you with people who share similar interests and preferences.",
      "Swipe right on profiles you like, and if they also swipe right on you, it's a match!",
    ],
  ),
];

class GetStartedFaqBox extends HookConsumerWidget {
  const GetStartedFaqBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AccountItemSessionBox(
        backgroundColor: context.buttonTextColor,
        boxPadding: EdgeInsets.zero,
        children: [
          FaqBox(
            faqItems: getStartedFaqs,
            itemSpacing: 16,
            boxPadding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ]);
  }
}
