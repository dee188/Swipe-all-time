import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/views/widgets/preview_audio_centric_box.dart';
import 'package:swipe/modules/goals/domain/model/goals.dart';
import 'package:swipe/modules/goals/presentation/components/goal_details_builder.dart';
import 'package:swipe/modules/home/data/model/home_feed_model.dart';
import 'package:swipe/modules/home/views/home/widget/home_feed_user_essential_box.dart';
import 'package:swipe/modules/matches/presentation/widget/about_user_box.dart';
import 'package:swipe/modules/matches/presentation/widget/user_interest_builder.dart';
import 'package:swipe/modules/profile/model/audio_model.dart';

import 'homefeed_essential_details_card.dart';

class UserHomeFeedDetailsBox extends ConsumerWidget {
  final HomeFeedProfileInfo matchInfo;

  const UserHomeFeedDetailsBox({
    super.key,
    required this.matchInfo,
  });

  // --- Data Parsers ----------------------------------------------------------

  GoalsDocument? _parseGoals() {
    final raw = matchInfo.metadata?.goals;
    if (raw == null || raw == "[]" || raw.trim().isEmpty) return null;

    try {
      return GoalsDocument.fromJson(jsonDecode(raw));
    } catch (e) {
      log.e('Failed to parse goals: $e');
      return null;
    }
  }

  List<String> _parseInterests() =>
      (matchInfo.metadata?.interests ?? []).whereType<String>().toList();

  List<AudioDocument> _parseAudioList() {
    final raw = matchInfo.metadata?.audio;
    if (raw == null || raw.trim().isEmpty || raw == "[]") return [];

    try {
      final decoded = jsonDecode(raw);

      if (decoded is Map<String, dynamic> && decoded['documents'] != null) {
        return AudioModel.fromJson(decoded).documents ?? [];
      }

      if (decoded is List) {
        return decoded
            .whereType<Map<String, dynamic>>()
            .map(AudioDocument.fromJson)
            .toList();
      }
    } catch (e) {
      log.e('Audio parsing error: $e');
    }
    return [];
  }

  bool _hasBio(String? bio) =>
      bio != null && bio.trim().isNotEmpty && bio != "unspecified";

  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metadata = matchInfo.metadata;
    if (metadata == null) return const SizedBox.shrink();

    final interests = _parseInterests();
    final audioList = _parseAudioList();
    final goals = _parseGoals();
    final bioText = _parseBioText(metadata.prompts);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- Bio Section ------------------------------------------------------

        if (_hasBio(bioText)) ...[
          AboutUserBox(bioMessage: bioText),
          addVerticalSpacing(AppSpacing.large),
        ],

        // --- Audio Section ----------------------------------------------------
        if (audioList.isNotEmpty) ...[
          PreviewAudionCentricBox(audios: audioList),
          addVerticalSpacing(AppSpacing.large),
        ],

        // --- Interests Section ------------------------------------------------
        if (interests.isNotEmpty) ...[
          UserInterestsBuilder(userInterests: interests),
          addVerticalSpacing(AppSpacing.large),
        ],

        // --- Essentials (work, location, lifestyle etc.) ----------------------
        HomeFeedUserEssentialBox(matchInfo: matchInfo),

        // --- Goals Section ----------------------------------------------------
        if (goals != null && metadata.hideGoals == "false") ...[
          addVerticalSpacing(AppSpacing.large),
          GoalsDetailsBuilder(goal: goals),
        ],

        // --- Images + Prompts -------------------------------------------------
        addVerticalSpacing(AppSpacing.large),
        HomeFeedEssentialsDetailsCard(matchInfo: matchInfo),

        SizedBox(height: AppSpacing.medium),
      ],
    );
  }

  // Helper: Convert JSON string of prompts into readable text
  String _parseBioText(String? rawPrompts) {
    if (rawPrompts == null || rawPrompts.trim().isEmpty || rawPrompts == "[]") {
      return "";
    }

    try {
      final decoded = jsonDecode(rawPrompts);

      if (decoded is List) {
        // Combine each prompt into: "Question — Answer"
        return decoded
            .whereType<Map<String, dynamic>>()
            .map((e) =>
                "${e['promptQuestion'] ?? ''} — ${e['promptAnswer'] ?? ''}")
            .join("\n\n");
      }
    } catch (e) {
      log.e('Bio prompt parsing error: $e');
      return rawPrompts;
    }

    return rawPrompts;
  }
}

// import 'dart:convert';

// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/config/theme/app_theme.dart';
// import 'package:swipe/core/api_handler/constants.dart';
// import 'package:swipe/core/image_handler/swipe_image_render.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/core/widget/custom_text.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/cores/others/logger_service.dart';
// import 'package:swipe/modules/authentication/views/widgets/preview_audio_centric_box.dart';
// import 'package:swipe/modules/goals/domain/model/goals.dart';
// import 'package:swipe/modules/goals/presentation/components/goal_details_builder.dart';
// import 'package:swipe/modules/home/data/model/home_feed_model.dart';
// import 'package:swipe/modules/home/views/home/widget/home_feed_user_essential_box.dart';
// import 'package:swipe/modules/matches/presentation/widget/about_user_box.dart';
// import 'package:swipe/modules/matches/presentation/widget/user_interest_builder.dart';
// import 'package:swipe/modules/profile/model/audio_model.dart';

// import 'homefeed_essential_details_card.dart';

// class UserHomeFeedDetailsBox extends ConsumerWidget {
//   final HomeFeedProfileInfo matchInfo;

//   const UserHomeFeedDetailsBox({
//     super.key,
//     required this.matchInfo,
//   });

//   GoalsDocument? _parseGoals() {
//     final raw = matchInfo.metadata?.goals;
//     if (raw == null || raw == "[]" || raw.trim().isEmpty) return null;

//     try {
//       return GoalsDocument.fromJson(jsonDecode(raw));
//     } catch (e) {
//       log.e('Failed to parse goals: $e');
//       return null;
//     }
//   }

//   List<String> _parseInterests() =>
//       (matchInfo.metadata?.interests ?? []).whereType<String>().toList();

//   List<AudioDocument> _parseAudioList() {
//     final raw = matchInfo.metadata?.audio;
//     if (raw == null || raw.trim().isEmpty || raw == "[]") return [];

//     try {
//       final decoded = jsonDecode(raw);
//       if (decoded is Map<String, dynamic> && decoded['documents'] != null) {
//         return AudioModel.fromJson(decoded).documents ?? [];
//       }
//       if (decoded is List) {
//         return decoded
//             .whereType<Map<String, dynamic>>()
//             .map(AudioDocument.fromJson)
//             .toList();
//       }
//     } catch (e) {
//       log.e('Audio parsing error: $e');
//     }
//     return [];
//   }

//   bool _hasBio(String? bio) =>
//       bio != null && bio.trim().isNotEmpty && bio != "unspecified";

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final metadata = matchInfo.metadata;
//     if (metadata == null) return const SizedBox.shrink();

//     final interests = _parseInterests();
//     final audioList = _parseAudioList();
//     final goals = _parseGoals();
//     final bioText = _parseBioText(metadata.prompts);

//     // ✅ Decode images list
//     List images = [];
//     try {
//       images = jsonDecode(metadata.images ?? "[]");
//     } catch (_) {
//       images = [];
//     }

//     // ✅ Extract image URLs safely
//     final List<String> imageUrls = images
//         .where((img) => img is Map && img["fileId"] != null)
//         .map<String>((img) => HelperFunctions.getFileUrl(
//               fileId: img["fileId"],
//               bucketId: ApiConstants.profileBucketId,
//             ))
//         .toList();

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // --- IMAGES -----------------------------------------------------------
//         if (imageUrls.isNotEmpty) ...[
//           SizedBox(
//             height: 260.h,
//             child: PageView.builder(
//               itemCount: imageUrls.length,
//               controller: PageController(viewportFraction: 0.9),
//               itemBuilder: (context, index) {
//                 return Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 6.w),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(16.r),
//                     child: SwipeImageWidget(
//                       imageUrl: imageUrls[index],
//                       fit: BoxFit.cover,
//                       usePlaceholder: true,
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // --- BASIC INFO ------------------------------------------------------
//         CustomText(
//           text: "${metadata.name ?? ''}, ${metadata.age ?? ''}",
//           size: 22.sp,
//           weight: FontWeight.w700,
//           color: context.blackColor,
//         ),
//         addVerticalSpacing(4),
//         CustomText(
//           text:
//               "${metadata.city ?? ''}, ${metadata.country ?? ''} • ${metadata.occupation ?? ''}",
//           size: 15.sp,
//           color: context.blackColor.withValues(alpha: .8),
//         ),
//         addVerticalSpacing(AppSpacing.medium),

//         // --- Bio Section ------------------------------------------------------
//         if (_hasBio(bioText) || _hasBio(metadata.prompts)) ...[
//           AboutUserBox(bioMessage: bioText),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // --- Audio Section ----------------------------------------------------
//         if (audioList.isNotEmpty) ...[
//           PreviewAudionCentricBox(audios: audioList),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // --- Interests Section ------------------------------------------------
//         if (interests.isNotEmpty) ...[
//           UserInterestsBuilder(userInterests: interests),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // --- Communication Style ---------------------------------------------
//         if ((metadata.communicationStyle ?? []).isNotEmpty) ...[
//           CustomText(
//             text: "Communication Style",
//             size: 18.sp,
//             weight: FontWeight.bold,
//           ),
//           addVerticalSpacing(6),
//           Wrap(
//             spacing: 8,
//             runSpacing: 6,
//             children: metadata.communicationStyle!
//                 .map<Widget>(
//                   (style) => Chip(
//                     label: Text(style),
//                     backgroundColor: context.primaryColor.withValues(alpha: .1),
//                   ),
//                 )
//                 .toList(),
//           ),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // --- Deal Breakers ----------------------------------------------------
//         if ((metadata.dealBreakers ?? []).isNotEmpty) ...[
//           CustomText(
//             text: "Deal Breakers",
//             size: 18.sp,
//             weight: FontWeight.bold,
//           ),
//           addVerticalSpacing(6),
//           Wrap(
//             spacing: 8,
//             runSpacing: 6,
//             children: metadata.dealBreakers!
//                 .map<Widget>(
//                   (deal) => Chip(
//                     label: Text(deal),
//                     backgroundColor: Colors.red.withValues(alpha: .1),
//                   ),
//                 )
//                 .toList(),
//           ),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // --- Important Values -------------------------------------------------
//         if ((metadata.importantValues ?? []).isNotEmpty) ...[
//           CustomText(
//             text: "Important Values",
//             size: 18.sp,
//             weight: FontWeight.bold,
//           ),
//           addVerticalSpacing(6),
//           Wrap(
//             spacing: 8,
//             runSpacing: 6,
//             children: metadata.importantValues!
//                 .map<Widget>(
//                   (val) => Chip(
//                     label: Text(val),
//                     backgroundColor: Colors.blueGrey.withValues(alpha: .1),
//                   ),
//                 )
//                 .toList(),
//           ),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // --- Lifestyle & Personal Info ----------------------------------------
//         HomeFeedUserEssentialBox(matchInfo: matchInfo),

//         // --- Goals Section ----------------------------------------------------
//         if (goals != null && metadata.hideGoals == "false") ...[
//           addVerticalSpacing(AppSpacing.large),
//           GoalsDetailsBuilder(goal: goals),
//         ],

//         // --- Prompts / Detailed Info ------------------------------------------
//         addVerticalSpacing(AppSpacing.large),
//         HomeFeedEssentialsDetailsCard(matchInfo: matchInfo),

//         SizedBox(height: AppSpacing.medium),
//       ],
//     );
//   }

//   String _parseBioText(String? rawPrompts) {
//     if (rawPrompts == null || rawPrompts.trim().isEmpty || rawPrompts == "[]") {
//       return "";
//     }
//     try {
//       final decoded = jsonDecode(rawPrompts);
//       if (decoded is List) {
//         return decoded
//             .whereType<Map<String, dynamic>>()
//             .map((e) =>
//                 "${e['promptQuestion'] ?? ''} — ${e['promptAnswer'] ?? ''}")
//             .join("\n\n");
//       }
//     } catch (e) {
//       log.e('Bio prompt parsing error: $e');
//       return rawPrompts;
//     }
//     return rawPrompts;
//   }
// }
