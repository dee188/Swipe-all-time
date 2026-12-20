import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../../../config/theme/app_theme.dart';
import '../../../../../core/audio_handler/audio_provider.dart';
import '../../../../../core/widget/core_widget_exporter.dart';
import '../../../../../core/widget/spacer.dart';

class ChatIsRecordingBox extends ConsumerWidget {
  const ChatIsRecordingBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioInfoState = ref.watch(audioPlayerProvider);
    return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      CustomText(
        text: audioInfoState.recordingTime ?? "00:00",
        size: 17,
        fontFamily: "Lato",
        weight: FontWeight.w600,
        color: context.blackColor,
      ),
      addHorizontalSpacing(AppSpacing.xSmall),
      Expanded(
        child: SizedBox(
          height: 40,
          child: ref
              .read(
                audioPlayerProvider.notifier,
              )
              .getRecordingWidget(),
        ),
      ),
    ]);
  }
}
