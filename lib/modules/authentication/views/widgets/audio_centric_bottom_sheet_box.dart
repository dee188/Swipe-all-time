import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/audio_handler/audio_info_state.dart';
import 'package:swipe/core/audio_handler/audio_provider.dart';
import 'package:swipe/core/audio_handler/recorder_audio_player.dart';
import 'package:swipe/core/utils/constants/string_constants.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/core/widget/spacer.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

import 'audio_radio_selector_builder.dart';

class AudioCentricBottomSheetBox extends ConsumerWidget {
  const AudioCentricBottomSheetBox({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioInfo = ref.watch(audioPlayerProvider);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          addVerticalSpacing(10.h),
          CustomText(
            text: "Audio-centric",
            size: 24.sp,
            weight: FontWeight.w700,
          ),
          addVerticalSpacing(8.h),
          CustomText(
            text: "You can choose to record any of the prompts below",
            size: 16.sp,
          ),
          addVerticalSpacing(20.h),
          AudioRadioSelectorBuilder(
            items: audioCentric,
            activeMembers: [audioInfo.currentRecordingValue ?? ""],
            onSelected: (v) => ref
                .read(audioPlayerProvider.notifier)
                .updateAudioState({"currentRecordingValue": v}),
          ),
          addVerticalSpacing(20.h),
          if (audioInfo.recordingState == RecordingState.completed)
            _IsPlayingBox(),
          if (audioInfo.isRecording == true) _IsRecordingBox(),
          addVerticalSpacing(20.h),
          SwipeButton(
            width: 200.w,
            text: audioInfo.recordingState == RecordingState.idle
                ? "Start recording"
                : audioInfo.recordingState == RecordingState.recording
                    ? "Recording..."
                    : "Save",
            loading: audioInfo.recordingState == RecordingState.completed &&
                (ref.watch(profileViewModelProvider).isUpdatingAudio ||
                    ref.watch(profileViewModelProvider).isCreatingAudio),
            onClick: audioInfo.currentRecordingValue != null &&
                    audioInfo.currentRecordingValue!.isNotEmpty
                ? () => handleRecording(audioInfo, ref) // unchanged
                : null,
          ),
          addVerticalSpacing(30.h),
        ],
      ),
    );
  }

  void handleRecording(AudioInfoState state, WidgetRef ref) {
    final notifier = ref.read(audioPlayerProvider.notifier);
    if (state.recordingState == RecordingState.idle) {
      notifier.startRecording();
    } else if (state.recordingState == RecordingState.recording) {
      notifier.stopRecording();
    } else {
      notifier.saveRecording();
    }
  }
}

class _IsPlayingBox extends ConsumerWidget {
  const _IsPlayingBox();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioInfoState = ref.watch(audioPlayerProvider);

    return RecorderPlayerBox(
      audioUrl: audioInfoState.recordingPath!,
      isUrl: false,
    );
  }
}

class _IsRecordingBox extends ConsumerWidget {
  const _IsRecordingBox();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioInfoState = ref.watch(audioPlayerProvider);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SvgPicture.asset(
          AppImage.micIcon,
          colorFilter: ColorFilter.mode(
            context.blackColor,
            BlendMode.srcIn,
          ),
        ),
        addHorizontalSpacing(AppSpacing.small),
        Expanded(
          child: SizedBox(
            height: 40.h,
            child: ref.read(audioPlayerProvider.notifier).getRecordingWidget(),
          ),
        ),
        // addHorizontalSpacing(AppSpacing.small),
        CustomText(
          text: audioInfoState.recordingTime ?? "00:00",
          size: 17.sp,
          fontFamily: "Lato",
          weight: FontWeight.w600,
          color: context.blackColor,
        ),
      ],
    );
  }
}

// class AudioCentricBottomSheetBox extends ConsumerWidget {
//   const AudioCentricBottomSheetBox({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final audioInfoState = ref.watch(audioPlayerProvider);
//     final state = ref.watch(profileViewModelProvider);

//     return SingleChildScrollView(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Column(
//             children: [
//               addVerticalSpacing(AppSpacing.small),
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: CustomText(
//                   text: "Audio-centric",
//                   size: 24.sp,
//                   weight: FontWeight.w700,
//                   fontFamily: "Lato",
//                 ),
//               ),
//               addVerticalSpacing(AppSpacing.small),
//               Align(
//                 alignment: Alignment.centerLeft,
//                 child: SizedBox(
//                   width: 308.w,
//                   child: CustomText(
//                     text:
//                         "You can choose to record any of the prompts given below",
//                     size: 16.sp,
//                   ),
//                 ),
//               ),
//               addVerticalSpacing(AppSpacing.medium),
//               AudioRadioSelectorBuilder(
//                 items: audioCentric,
//                 activeMembers: [audioInfoState.currentRecordingValue ?? ""],
//                 onSelected: (toRecord) {
//                   ref.read(audioPlayerProvider.notifier).updateAudioState({
//                     "currentRecordingValue": toRecord,
//                   });
//                 },
//               ),
//             ],
//           ),
//           Column(
//             children: [
//               addVerticalSpacing(AppSpacing.large),
//               Column(
//                 children: [
//                   if (audioInfoState.recordingState == RecordingState.completed)
//                     _IsPlayingBox(),
//                   if (audioInfoState.isRecording ?? false) _IsRecordingBox(),
//                   addVerticalSpacing(AppSpacing.xSmall),
//                   CustomDivider(
//                     color: context.isDarkMode ? Colors.transparent : null,
//                   ),
//                   addVerticalSpacing(AppSpacing.small),
//                 ],
//               ),
//               SwipeButton(
//                 width: 200,
//                 text: "",
//                 loading:
//                     audioInfoState.recordingState == RecordingState.completed &&
//                         (state.isUpdatingAudio || state.isCreatingAudio),
//                 onClick: audioInfoState.currentRecordingValue != null &&
//                         audioInfoState.currentRecordingValue!.isNotEmpty
//                     ? () => handleRecording(audioInfoState, ref)
//                     : null,
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     if (audioInfoState.recordingState == RecordingState.idle)
//                       SvgPicture.asset(
//                         AppImage.micIcon,
//                         colorFilter: context.isDarkMode
//                             ? ColorFilter.mode(
//                                 ThemeColors.darkIconBoxColor,
//                                 BlendMode.srcIn,
//                               )
//                             : null,
//                       ),
//                     if (audioInfoState.recordingState ==
//                         RecordingState.recording)
//                       CircleAvatar(
//                         radius: 15.r,
//                         backgroundColor: HexColor("#B0A7E1"),
//                         child: SvgPicture.asset(
//                           AppImage.playIcon,
//                           height: 10.h,
//                           colorFilter: ColorFilter.mode(
//                             context.isDarkMode
//                                 ? ThemeColors.darkIconBoxColor
//                                 : context.whiteColor,
//                             BlendMode.srcIn,
//                           ),
//                         ),
//                       ),
//                     addHorizontalSpacing(AppSpacing.small),
//                     CustomText(
//                       text: audioInfoState.recordingState == RecordingState.idle
//                           ? "Start recording"
//                           : audioInfoState.recordingState ==
//                                   RecordingState.recording
//                               ? "Recording......"
//                               : "Save",
//                       size: 16.sp,
//                       weight: FontWeight.w600,
//                       color: context.isDarkMode
//                           ? ThemeColors.darkIconBoxColor
//                           : context.whiteColor,
//                     ),
//                   ],
//                 ),
//               ),
//               addVerticalSpacing(AppSpacing.medium),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// void handleRecording(AudioInfoState state, WidgetRef ref) {
//   final notifier = ref.read(audioPlayerProvider.notifier);
//   if (state.recordingState == RecordingState.idle) {
//     notifier.startRecording();
//   } else if (state.recordingState == RecordingState.recording) {
//     notifier.stopRecording();
//   } else {
//     notifier.saveRecording();
//   }
// }

// class _IsPlayingBox extends ConsumerWidget {
//   const _IsPlayingBox();

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final audioInfoState = ref.watch(audioPlayerProvider);

//     return RecorderPlayerBox(
//       audioUrl: audioInfoState.recordingPath!,
//       isUrl: false,
//     );
//   }
// }

// class _IsRecordingBox extends ConsumerWidget {
//   const _IsRecordingBox();

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final audioInfoState = ref.watch(audioPlayerProvider);
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         SvgPicture.asset(
//           AppImage.micIcon,
//           colorFilter: ColorFilter.mode(
//             context.blackColor,
//             BlendMode.srcIn,
//           ),
//         ),
//         addHorizontalSpacing(AppSpacing.small),
//         Expanded(
//           child: SizedBox(
//             height: 40.h,
//             child: ref.read(audioPlayerProvider.notifier).getRecordingWidget(),
//           ),
//         ),
//         // addHorizontalSpacing(AppSpacing.small),
//         CustomText(
//           text: audioInfoState.recordingTime ?? "00:00",
//           size: 17.sp,
//           fontFamily: "Lato",
//           weight: FontWeight.w600,
//           color: context.blackColor,
//         ),
//       ],
//     );
//   }
// }
