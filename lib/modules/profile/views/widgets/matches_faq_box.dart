import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/spacer.dart'
    show AppSpacing, addVerticalSpacing;
import 'package:swipe/modules/profile/views/components/account_item_session_box.dart'
    show AccountItemSessionBox;

import '../../../../config/theme/app_theme.dart';
import '../../../../core/utils/core_utils_exporter.dart';
import '../../../../core/widget/custom_text.dart' show CustomText;
import '../../../../core/widget/rich_text/rich_text_exporter.dart';

class MatchesFaqBox extends HookConsumerWidget {
  const MatchesFaqBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final showInfo = useState(false);
    final showJoinInfo = useState(false);

    return AccountItemSessionBox(
      backgroundColor: context.buttonTextColor,
      boxPadding: EdgeInsets.zero,
      children: [
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 53),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              addVerticalSpacing(AppSpacing.medium),
              _buildToggleSection(
                title: "How Do Matches Work?",
                context: context,
                isExpanded: showInfo.value,
                onTap: () => showInfo.value = !showInfo.value,
                content: _buildEventTypesContent(context),
              ),
              addVerticalSpacing(AppSpacing.medium),
              const CustomDivider(),
              addVerticalSpacing(AppSpacing.medium),
              _buildToggleSection(
                title: "Ways to Get More Matches:",
                context: context,
                isExpanded: showJoinInfo.value,
                onTap: () => showJoinInfo.value = !showJoinInfo.value,
                content: _buildGetMoreMatchesInstructions(context),
              ),
              addVerticalSpacing(AppSpacing.medium),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildToggleSection({
    required String title,
    required BuildContext context,
    required bool isExpanded,
    required VoidCallback onTap,
    required List<Widget> content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onTap,
          child: Container(
            color: Colors.transparent,
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.small),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CustomText(
                  text: title,
                  weight: FontWeight.w500,
                  size: 16,
                  color: context.blackColor,
                ),
                Icon(
                  Icons.keyboard_arrow_down_outlined,
                  color: context.ashColor,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
        if (isExpanded) ...[
          addVerticalSpacing(10),
          ...content,
        ]
      ],
    );
  }

  List<Widget> _buildEventTypesContent(BuildContext context) {
    final List<Map<String, String>> events = [
      {
        'title': 'Swipe Right',
        'desc': ' - Like someone, and if they like you back, it’s a match!.'
      },
      {
        'title': 'Instant Chats',
        'desc': ' - Start a conversation right away with mutual matches.'
      },
      {
        'title': 'Smart Suggestions',
        'desc':
            ' - Our algorithm learns your preferences and improves matches over time'
      },
    ];

    return events
        .map((event) => RichTextWidget(texts: [
              BaseText(
                text: event['title']!,
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.w700,
                  color: context.ashColor,
                  fontSize: 13,
                ),
              ),
              BaseText(
                text: event['desc']!,
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.w400,
                  color: context.ashColor,
                  fontSize: 13,
                ),
              ),
            ]).paddingSymmetric(horizontal: AppSpacing.medium))
        .toList();
  }

  List<Widget> _buildGetMoreMatchesInstructions(BuildContext context) {
    final List<Map<String, String>> events = [
      {
        'title': 'Optimize Your Profile',
        'desc': ' - Add great photos and an engaging bio.'
      },
      {
        'title': 'Use Boost & Super Likes',
        'desc': ' - Get noticed by more people.'
      },
      {
        'title': 'Upgrade to Premium',
        'desc': ' - See who likes you and match faster.'
      },
      {
        'title': 'Match with Confidence',
        'desc':
            ' - We prioritize trust and security with profile verification and privacy controls, so you can connect with confidence'
      },
    ];

    return events
        .map((event) => RichTextWidget(texts: [
              BaseText(
                text: event['title']!,
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.w700,
                  color: context.ashColor,
                  fontSize: 13,
                ),
              ),
              BaseText(
                text: event['desc']!,
                style: GoogleFonts.lato(
                  fontWeight: FontWeight.w400,
                  color: context.ashColor,
                  fontSize: 13,
                ),
              ),
            ]).paddingSymmetric(horizontal: AppSpacing.medium))
        .toList();
  }
}
