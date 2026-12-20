import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/audio_handler/audio_info_state.dart';
import 'package:swipe/core/audio_handler/audio_provider.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/authentication/models/profile_details_model.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

import 'centric_audio_box.dart';

class AudioRadioSelectorBuilder extends ConsumerWidget {
  final List<String> items;
  final Function(String) onSelected;
  final List<String>? activeMembers;
  const AudioRadioSelectorBuilder({
    super.key,
    required this.items,
    required this.onSelected,
    this.activeMembers,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileState = ref.watch(profileViewModelProvider);
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(vertical: 20),
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (ctx, index) {
        final String item = items[index];
        AudioInfo? audioInfo = profileState.profileDetails?.audios
            ?.firstWhereOrNull((audioInfo) => audioInfo.topic == item);
        return GestureDetector(
          onTap: () => onSelected(item),
          child: Row(children: [
            Expanded(
              child: AudioRadioItemBox(
                label: item,
                isSelected: activeMembers?.contains(item) ?? false,
              ),
            ),
            if (audioInfo != null) ...[
              CentricAudioBox(
                audioUrl: audioInfo.url,
              ),
            ]
          ]),
        );
      },
      separatorBuilder: (_, index) => addVerticalSpacing(
        15,
      ),
      itemCount: items.length,
    );
  }
}

extension on List<AudioInfo>? {
  AudioInfo? firstWhereOrNull(bool Function(dynamic audioInfo) param0) {
    for (var audioInfo in this ?? []) {
      if (param0(audioInfo)) {
        return audioInfo;
      }
    }
    return null;
  }
}

class AudioRadioItemBox extends ConsumerWidget {
  final String label;
  final bool isSelected;
  final double? spacer;
  const AudioRadioItemBox({
    super.key,
    required this.label,
    required this.isSelected,
    this.spacer,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AudioInfoState audioState = ref.watch(audioPlayerProvider);
    bool haveAudio =
        audioState.audioCentricRecords?.containsKey(label) ?? false;
    return Stack(children: [
      Container(
        height: context.isSmallDevice ? 50 : 55,
        padding: EdgeInsets.symmetric(
          horizontal: 20,
        ),
        decoration: BoxDecoration(
          color: isSelected ? context.secondaryColor : context.whiteColor,
          borderRadius: BorderRadius.circular(
            60,
          ),
        ),
        child:
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          CustomText(
            text: label,
            color: isSelected ? context.primaryColor : context.blackColor,
            size: 16,
            fontFamily: "Lato",
          ),
          if (spacer != null) addHorizontalSpacing(spacer!),
          Container(
            height: 15,
            width: 15,
            decoration: BoxDecoration(
              color: isSelected ? context.violetColor : context.whiteColor,
              border: Border.all(
                color: isSelected ? context.violetColor : context.textGreyColor,
                width: 1,
              ),
              borderRadius: BorderRadius.circular(
                100,
              ),
            ),
          )
        ]),
      ),
      if (haveAudio)
        Positioned(
            top: 10,
            right: 50,
            child: SvgPicture.asset(
              AppImage.soundIcon,
              height: 12,
              colorFilter: ColorFilter.mode(
                context.purpleColor,
                BlendMode.srcIn,
              ),
            ))
    ]);
  }
}
