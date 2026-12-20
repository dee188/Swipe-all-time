import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/audio_handler/recorder_audio_player.dart';
import 'package:swipe/core/widget/custom_text.dart';
import 'package:swipe/modules/profile/model/audio_model.dart'; // <-- new

class PreviewAudionCentricBox extends ConsumerWidget {
  final List<AudioDocument> audios;
  final String Function(String fileId)? resolveAudioUrl; // optional resolver

  const PreviewAudionCentricBox({
    super.key,
    required this.audios,
    this.resolveAudioUrl,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Build URLs from fileIds
    final urls = audios
        .map((a) => (resolveAudioUrl != null)
            ? resolveAudioUrl!(a.fileId ?? '')
            : (a.fileId ?? ''))
        .where((u) => u.isNotEmpty)
        .toList();

    if (urls.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(
          text: audios.first.promptQuestion ?? 'Audio prompt',
          color: context.textBlackColor,
          fontFamily: "Lato",
          weight: FontWeight.w500,
          isItalic: true,
          size: 16,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RecorderPlayerBox(
              audioUrl: urls.first, // play the first audio
              isUrl: true,
              hideButton: true,
            ),
          ],
        ),
      ],
    );
  }
}
