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

class EventFaqBox extends HookConsumerWidget {
  const EventFaqBox({super.key});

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
                title: "Types of Events",
                context: context,
                isExpanded: showInfo.value,
                onTap: () => showInfo.value = !showInfo.value,
                content: _buildEventTypesContent(context),
              ),
              addVerticalSpacing(AppSpacing.medium),
              const CustomDivider(),
              addVerticalSpacing(AppSpacing.medium),
              _buildToggleSection(
                title: "How to join",
                context: context,
                isExpanded: showJoinInfo.value,
                onTap: () => showJoinInfo.value = !showJoinInfo.value,
                content: _buildJoinInstructions(context),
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
        'title': 'Speed Dating & Mixers',
        'desc': ' - Meet new people in a fun, relaxed setting.'
      },
      {
        'title': 'VIP & Activity-Based Events',
        'desc': ' - Exclusive gatherings for premium members.'
      },
      {
        'title': 'Virtual Events',
        'desc': ' - Online speed dating and interactive hangouts.'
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

  List<Widget> _buildJoinInstructions(BuildContext context) {
    final List<String> instructions = [
      "• Browse the Events Tab and RSVP",
      "• Verify Your Profile for safety",
      "• Show up and enjoy real connections!",
      "• We ensure verified attendees, event moderators, ",
      "• We ensure verified attendees, event moderators, and clear community guidelines for a secure experience. ",
    ];

    return instructions
        .map((text) => CustomText(
              text: text,
              color: context.ashColor,
              fontFamily: "Alata",
              size: 15,
            ).paddingSymmetric(horizontal: AppSpacing.medium))
        .toList();
  }
}
