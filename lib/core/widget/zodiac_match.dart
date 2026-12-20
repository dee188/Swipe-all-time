import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/constants/constants.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/core/widget/spacer.dart';

class BestMatchesSheet extends HookConsumerWidget {
  const BestMatchesSheet({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: Constants.pageHorizontalPadding,
        vertical: 24.h,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CustomText(
            text: 'Best Matches for Aries:',
            size: 32.sp,
            letterSpacing: -1,
            weight: FontWeight.w700,
            color: context.buttonColor,
          ),
          addVerticalSpacing(16),
          _buildMatchItem(
            emoji: '🔥',
            title: '1. Leo (July 23 – August 22)',
            reason:
                'Why it works: Both are fire signs — passionate, confident, and ambitious. They fuel each other’s energy and share a zest for life.',
            dynamic: 'Dynamic: Power couple energy, adventurous, loyal.',
          ),
          addVerticalSpacing(16),
          _buildMatchItem(
            emoji: '🔥',
            title: '2. Sagittarius (Nov 22 – Dec 21)',
            reason:
                'Why it works: Sagittarius is spontaneous and freedom-loving, matching Aries’ adventurous and fun-loving spirit.',
            dynamic:
                'Dynamic: Exciting, open-minded, growth-oriented relationship.',
          ),
          addVerticalSpacing(16),
          _buildMatchItem(
            emoji: '🎭',
            title: '3. Gemini (May 21 – June 20)',
            reason:
                'Why it works: Gemini’s playful curiosity complements Aries’ enthusiasm. They both love new experiences and have a fast-paced connection.',
            dynamic: 'Dynamic: Mentally stimulating, humorous, dynamic.',
          ),
          addVerticalSpacing(16),
          _buildMatchItem(
            emoji: '🎭',
            title: '4. Aquarius (Jan 20 – Feb 18)',
            reason:
                'Why it works: Aquarius’ creativity and independent streak match well with Aries’ pioneering nature. Both are bold thinkers.',
            dynamic: 'Dynamic: Unconventional, visionary, energetic.',
          ),
        ],
      ),
    );
  }

  Widget _buildMatchItem({
    required String emoji,
    required String title,
    required String reason,
    required String dynamic,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: '$emoji $title',
          size: 16.sp,
          weight: FontWeight.w600,
          color: Colors.black,
        ),
        addVerticalSpacing(8),
        _buildBullet(reason),
        addVerticalSpacing(4),
        _buildBullet(dynamic),
      ],
    );
  }

  Widget _buildBullet(String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: '• ',
          size: 14.sp,
          color: Colors.black87,
        ),
        Expanded(
          child: CustomText(
            text: text,
            size: 14.sp,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }
}
