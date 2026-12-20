import 'dart:async';

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';

import '../../config/theme/app_theme.dart';
import '../utils/core_utils_exporter.dart';
import '../utils/duration_converter.dart';
import '../widget/rotating_image_loader.dart';
import 'audio_provider.dart';
import 'recorder_audio_player.dart';

class AudioPlayerBox extends StatefulHookConsumerWidget {
  final String audioUrl;
  final String fileId;
  final Color? indicatorColor;
  final Function(PlayerController?) controllerHandler;
  final Function(String)? onTimeUpdate;

  const AudioPlayerBox({
    super.key,
    required this.audioUrl,
    required this.fileId,
    required this.controllerHandler,
    this.onTimeUpdate,
    this.indicatorColor,
  });

  @override
  AudioPlayerBoxState createState() => AudioPlayerBoxState();
}

class AudioPlayerBoxState extends ConsumerState<AudioPlayerBox> {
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
    Future.microtask(() {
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
    try {
      playerStyle = PlayerWaveStyle(
        fixedWaveColor: widget.indicatorColor ?? Colors.white,
        liveWaveColor: context.purpleColor,
        showBottom: false,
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
                isUrl: true,
                noOfSamples: samples,
              );

      if (playerController != null) {
        waveformData = playerController?.waveformData;
        log.d("::::I entered the not null room");
        widget.controllerHandler(playerController);
        _setupPlayerListeners();
        playerController?.setFinishMode(finishMode: FinishMode.pause);
        playerController?.startPlayer();
        playerController?.pausePlayer();
      }

      setState(() {});
    } catch (e) {
      log.d("::::An error occurred :::::${e.toString()}");
    }
  }

  void _setupPlayerListeners() {
    // Listen for duration updates
    _durationSubscription =
        playerController?.onCurrentDurationChanged.listen((duration) {
      currentTime = Duration(milliseconds: duration).playTime;

      if (widget.onTimeUpdate != null) {
        widget.onTimeUpdate!(currentTime);
      }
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
        ref.read(audioPlayerProvider.notifier).changePlayingFile(
              widget.fileId,
            );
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
    ref.listen(audioPlayerProvider, (prev, next) {
      if (next.playingId != widget.fileId && prev?.playingId == widget.fileId) {
        playerController?.pausePlayer();
      }
    });
    if (playerController == null) {
      return const Center(
        child: RotatingImageLoader(
          imagePath: AppImage.loader,
          size: 20,
        ),
      );
    }

    return AudioWaveFormBox(
      playerController: playerController!,
      waveformData: waveformData,
      playerStyle: playerStyle,
    );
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
      size: const Size(200, 50),
      playerWaveStyle: playerStyle,
    );
  }
}
