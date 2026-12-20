import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/model/profile/preference_model_res.dart';
import 'package:swipe/model/profile/user_profile_res.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/matches/presentation/widget/matches_widget_exporter.dart';
import 'package:swipe/modules/matches/presentation/widget/prompts_preview.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class UserFullDetailsBox extends ConsumerWidget {
  final ProfileData profileInfo;
  final PreferenceData? preferenceInfo;

  const UserFullDetailsBox({
    super.key,
    required this.profileInfo,
    this.preferenceInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileDetailsInfo =
        ref.watch(profileViewModelProvider).customProfileDetails ??
            ProfileDetailsInfo();

    final userInterests = profileInfo.interests ?? [];
    final dealBreakers = profileInfo.dealBreakers ?? [];
    final values = profileInfo.importantValues ?? [];
    final comms = profileInfo.communicationStyle ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if ((profileDetailsInfo.bio?.isNotEmpty ?? false)) ...[
          AboutUserBox(bioMessage: profileDetailsInfo.bio ?? ""),
          addVerticalSpacing(AppSpacing.large),
        ],
        if (userInterests.isNotEmpty) ...[
          UserInterestsBuilder(userInterests: userInterests),
          addVerticalSpacing(AppSpacing.large),
        ],
        UserEssentialBox(
          preferenceInfo: preferenceInfo,
          profileInfo: profileInfo,
        ),
        if (comms.isNotEmpty) ...[
          addVerticalSpacing(AppSpacing.large),
          ProfilePreviewBox(
            title: "Communication Style",
            prompts: comms.map((c) => {"text": c}).toList(),
          ),
        ],
        if (dealBreakers.isNotEmpty) ...[
          addVerticalSpacing(AppSpacing.large),
          ProfilePreviewBox(
            title: "Deal Breakers",
            prompts: dealBreakers.map((c) => {"text": c}).toList(),
          ),
        ],
        if (values.isNotEmpty) ...[
          addVerticalSpacing(AppSpacing.large),
          ProfilePreviewBox(
            title: "Important Values",
            prompts: values.map((c) => {"text": c}).toList(),
          ),
        ],
        addVerticalSpacing(AppSpacing.large),
      ],
    );
  }
}
// import 'package:flutter/material.dart';
// import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/widget/spacer.dart';
// import 'package:swipe/model/onboarding/prompt_model_response.dart';
// import 'package:swipe/model/profile/preference_model_res.dart';
// import 'package:swipe/model/profile/user_profile_res.dart';
// import 'package:swipe/modules/authentication/models/profile_details_model.dart';
// import 'package:swipe/modules/authentication/others/profile_setup/provider/prompt_provider.dart';
// import 'package:swipe/modules/authentication/views/widgets/preview_audio_centric_box.dart';
// import 'package:swipe/modules/goals/domain/view_model/goal_view_model.dart';
// import 'package:swipe/modules/goals/presentation/components/goal_details_builder.dart';
// import 'package:swipe/modules/matches/presentation/widget/matches_widget_exporter.dart';
// import 'package:swipe/modules/matches/presentation/widget/prompts_preview.dart';
// import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

// class UserFullDetailsBox extends ConsumerWidget {
//   final ProfileData profileInfo;
//   final PreferenceData? preferenceInfo;

//   const UserFullDetailsBox({
//     super.key,
//     required this.profileInfo,
//     required this.preferenceInfo,
//   });

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final goalState = ref.watch(goalsViewModelProvider);
//     final promptState = ref.watch(promptsProvider);
//     final hasGoals = goalState.goals?.documents?.isNotEmpty ?? false;

//     final userInterests = (profileInfo.interests?.isNotEmpty ?? false)
//         ? profileInfo.interests!
//         : (preferenceInfo?.interestPreference ?? []);

//     final profileDetailsInfo =
//         ref.watch(profileViewModelProvider).customProfileDetails ??
//             ProfileDetailsInfo();

//     final audioDocs =
//         ref.watch(profileViewModelProvider).audioModel?.documents ?? [];

//     final prompts = promptState.documents ?? const <PromptDocument>[];
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // 🎵 Voice prompt
//         if (audioDocs.isNotEmpty) ...[
//           PreviewAudionCentricBox(audios: audioDocs),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // 📜 About me
//         if ((profileDetailsInfo.bio?.isNotEmpty ?? false)) ...[
//           AboutUserBox(bioMessage: profileDetailsInfo.bio ?? ""),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // 🎯 Interests
//         if (userInterests.isNotEmpty) ...[
//           UserInterestsBuilder(userInterests: userInterests),
//           addVerticalSpacing(AppSpacing.large),
//         ],

//         // 📌 Essentials
//         UserEssentialBox(
//           preferenceInfo: preferenceInfo,
//           profileInfo: profileInfo,
//         ),

//         // 🏆 Goals
//         if (hasGoals) ...[
//           addVerticalSpacing(AppSpacing.large),
//           GoalsDetailsBuilder(goal: goalState.goals!.documents!.first),
//         ],

//         // 💬 Prompts
//         if (prompts.isNotEmpty) ...[
//           addVerticalSpacing(AppSpacing.large),
//           PromptPreviewBox(prompts: prompts),
//         ],

//         // 🖼️ Prompts with images (events)
//         if ((profileDetailsInfo.images?.isNotEmpty ?? false)) ...[
//           addVerticalSpacing(AppSpacing.large),
//           EssentialsDetailsEventCard(profileDetailsInfo: profileDetailsInfo),
//         ],

//         addVerticalSpacing(AppSpacing.large),
//       ],
//     );
//   }
// }
