import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/home/views/home/widget/homefeed_essential_details_card.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

class EssentialsDetailsEventCard extends ConsumerWidget {
  final ProfileDetailsInfo profileDetailsInfo;
  const EssentialsDetailsEventCard({
    super.key,
    required this.profileDetailsInfo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prompts = ref
        .read(profileViewModelProvider.notifier)
        .getPrompts(profileDetailsInfo);

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 15),
      itemBuilder: (ctx, index) {
        return ProfileDetailsImageSessionBox(
          index: index,
          userId: profileDetailsInfo.id,
          image: profileDetailsInfo.images![index],
          prompt: index < prompts.length ? prompts[index] : null,
        );
      },
      separatorBuilder: (_, __) => addVerticalSpacing(AppSpacing.xLarge),
      itemCount: profileDetailsInfo.images?.length ?? 0,
    );
  }
}
