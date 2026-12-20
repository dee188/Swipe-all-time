import 'dart:async';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../config/theme/app_theme.dart';
import '../utils/core_utils_exporter.dart';
import '../utils/duration_converter.dart';
import '../widget/core_widget_exporter.dart';
import '../widget/spacer.dart';
import 'audio_provider.dart';

enum WidgetAudioState { initialized, playing, paused, initializing, stopped }

class RecorderPlayerBox extends StatefulHookConsumerWidget {
  final String audioUrl;
  final bool isUrl;
  final bool hideButton;

  const RecorderPlayerBox({
    super.key,
    required this.audioUrl,
    required this.isUrl,
    this.hideButton = false,
  });

  @override
  RecorderPlayerBoxState createState() => RecorderPlayerBoxState();
}

class RecorderPlayerBoxState extends ConsumerState<RecorderPlayerBox> {
  String currentTime = "00:00";
  List<double>? waveformData;
  WidgetAudioState audioPlayState = WidgetAudioState.initializing;
  PlayerController? playerController;
  late final PlayerWaveStyle playerStyle;

  StreamSubscription<int>? _durationSubscription;
  StreamSubscription<PlayerState>? _stateSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsFlutterBinding.ensureInitialized().addPostFrameCallback((_) {
      _initializePlayer();
    });
  }

  @override
  void dispose() {
    _durationSubscription?.cancel();
    _stateSubscription?.cancel();
    playerController?.dispose();
    super.dispose();
  }

  Future<void> _initializePlayer() async {
    playerStyle = PlayerWaveStyle(
      fixedWaveColor: context.blackColor,
      liveWaveColor: context.purpleColor,
      showBottom: true,
      showSeekLine: true,
      waveCap: StrokeCap.round,
      seekLineColor: context.purpleColor,
      waveThickness: 3,
      backgroundColor: Colors.transparent,
      scaleFactor: 150.0,
      spacing: 4,
      scrollScale: 1.0,
    );

    final samples =
        playerStyle.getSamplesForWidth((context.deviceWidth - 20) / 2);

    // Prepare the player and extract waveform data

    playerController =
        await ref.read(audioPlayerProvider.notifier).preparePlayer(
              filePath: widget.audioUrl,
              isUrl: widget.isUrl,
              noOfSamples: samples,
            );

    if (playerController != null) {
      waveformData = playerController?.waveformData;
      _setupPlayerListeners();
      playerController?.setFinishMode(finishMode: FinishMode.pause);
      playerController?.startPlayer();

      if (widget.hideButton) {
        playerController?.pausePlayer();
      }
    }

    setState(() {});
  }

  void _setupPlayerListeners() {
    // Listen for duration updates
    _durationSubscription =
        playerController?.onCurrentDurationChanged.listen((duration) {
      setState(() {
        currentTime = Duration(milliseconds: duration).playTime;
      });
    });

    // Listen for state changes
    _stateSubscription = playerController?.onPlayerStateChanged.listen((state) {
      setState(() {
        audioPlayState = _mapPlayerStateToWidgetState(state);
      });
    });
  }

  WidgetAudioState _mapPlayerStateToWidgetState(PlayerState state) {
    switch (state) {
      case PlayerState.playing:
        return WidgetAudioState.playing;
      case PlayerState.paused:
        return WidgetAudioState.paused;
      case PlayerState.stopped:
        return WidgetAudioState.stopped;
      case PlayerState.initialized:
        return WidgetAudioState.initialized;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (playerController == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SizedBox(
      width: 322.5.w,
      child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomText(
              text: currentTime,
              size: 17,
              fontFamily: "Lato",
              weight: FontWeight.w600,
              color: context.blackColor,
            ),
            addHorizontalSpacing(AppSpacing.small),
            GestureDetector(
              onTap: _togglePlayPause,
              child: SvgPicture.asset(
                audioPlayState == WidgetAudioState.playing
                    ? AppImage.pauseIcon
                    : AppImage.playIcon,
                height: 20,
                colorFilter: ColorFilter.mode(
                  context.purpleColor,
                  BlendMode.srcIn,
                ),
              ),
            ),
            addHorizontalSpacing(AppSpacing.small),
            Expanded(
              child: AudioWaveFormBox(
                playerController: playerController!,
                waveformData: waveformData,
                playerStyle: playerStyle,
              ),
            ),
            if (!widget.hideButton) ...[
              addHorizontalSpacing(AppSpacing.small),
              GestureDetector(
                onTap: _deleteRecentRecording,
                child: SvgPicture.asset(AppImage.trashIcon),
              ),
            ],
          ]),
    );
  }

  void _togglePlayPause() {
    setState(() {
      if (audioPlayState == WidgetAudioState.playing) {
        playerController?.pausePlayer();
        audioPlayState = WidgetAudioState.paused;
      } else {
        playerController?.startPlayer();
        audioPlayState = WidgetAudioState.playing;
      }
    });
  }

  void _deleteRecentRecording() {
    ref.read(audioPlayerProvider.notifier).deleteRecentRecording();
  }
}

class AudioWaveFormBox extends StatelessWidget {
  final PlayerController playerController;
  final List<double>? waveformData;
  final PlayerWaveStyle playerStyle;

  const AudioWaveFormBox({
    super.key,
    required this.playerController,
    required this.waveformData,
    required this.playerStyle,
  });

  @override
  Widget build(BuildContext context) {
    return AudioFileWaveforms(
      playerController: playerController,
      continuousWaveform: true,
      waveformData: waveformData ?? [],
      padding: const EdgeInsets.only(right: 8, bottom: 0),
      margin: EdgeInsets.zero,
      waveformType: WaveformType.fitWidth,
      size: const Size(170, 50),
      playerWaveStyle: playerStyle,
    );
  }
}
