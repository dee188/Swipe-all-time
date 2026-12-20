import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:swipe/modules/home/data/model/matched_story_res.dart';
import 'package:swipe/modules/matches/models/match_response.dart';
import 'package:swipe/modules/matches/presentation/widget/like_section.dart';
import 'package:swipe/modules/matches/presentation/widget/matches_user_card.dart';

class MatchesBuilder extends StatelessWidget {
  final List<MatchInfo> matches;
  final List<MatchStoryInfo> matchStory;
  final int? totalLikesCount;
  final bool isStoryLoading;
  final bool isMatchesLoading;

  const MatchesBuilder({
    super.key,
    required this.matches,
    required this.matchStory,
    this.totalLikesCount,
    required this.isStoryLoading,
    required this.isMatchesLoading,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = MediaQuery.sizeOf(context).width >= 768;
    final crossAxisCount = isTablet ? 3 : 2;

// ✅ Sum all viewCount values
    final likesCount = matchStory.fold<int>(
      0,
      (sum, item) => sum + (item.viewCount ?? 0),
    );
    return Column(
      children: [
        Skeletonizer(
          enabled: isStoryLoading,
          child: LikesSection(
            totalLikesCount: likesCount,
            matchStory: matchStory,
          ),
        ),
        SizedBox(height: 12.h),
        Skeletonizer(
          enabled: isMatchesLoading,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: matches.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16.h,
              crossAxisSpacing: 16.w,
              childAspectRatio: 0.68,
            ),
            itemBuilder: (_, i) => MatchesUserCard(matchInfo: matches[i]),
          ),
        ),
      ],
    );
  }
}
