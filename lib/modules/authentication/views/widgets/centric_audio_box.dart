// import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
// import 'package:swipe/core/audio_handler/audio_provider.dart';
// import 'package:swipe/core/utils/core_utils_exporter.dart';
// import 'package:swipe/modules/authentication/presentation/shared/widget/themed_image_render.dart';
import 'package:just_audio/just_audio.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/utils/assets_managment.dart';
import 'package:swipe/core/widget/core_widget_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';

//provider to hold the active playing item
final currentPlayingCentric = StateProvider<String>(
  (_) => "",
);

class CentricAudioBox extends ConsumerStatefulWidget {
  final String audioUrl;

  const CentricAudioBox({super.key, required this.audioUrl});

  @override
  ConsumerState<CentricAudioBox> createState() => _CentricAudioBoxState();
}

class _CentricAudioBoxState extends ConsumerState<CentricAudioBox> {
  late AudioPlayer _player;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
    _init();
  }

  Future<void> _init() async {
    log.d('Audio URL: ${widget.audioUrl}');
    try {
      // await _player.setUrl('https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3');
      await _player.setUrl(widget.audioUrl);
    } catch (e) {
      log.d('Failed to load audio: $e');
      // Optional: show a fallback UI or notify the user
    }
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen to changes in active playing audio
    ref.listen<String>(currentPlayingCentric, (_, next) {
      if (next != widget.audioUrl) {
        _player.pause();
      }
    });

    return StreamBuilder<PlayerState>(
      stream: _player.playerStateStream,
      builder: (context, snapshot) {
        final playerState = snapshot.data;
        final playing = playerState?.playing;
        final processingState = playerState?.processingState;

        if (processingState == ProcessingState.loading ||
            processingState == ProcessingState.buffering) {
          return RotatingImageLoader(
            imagePath: AppImage.loader,
            size: 20,
          );
        } else if (playing != true) {
          return IconButton(
            padding: EdgeInsets.all(3),
            icon: Icon(Icons.play_arrow),
            iconSize: 20,
            color: context.blackColor,
            onPressed: () {
              _player.play();
              ref.read(currentPlayingCentric.notifier).state = widget.audioUrl;
            },
          );
        } else if (processingState != ProcessingState.completed) {
          return IconButton(
            padding: EdgeInsets.all(3),
            icon: Icon(Icons.pause),
            iconSize: 20,
            color: context.blackColor,
            onPressed: _player.pause,
          );
        } else {
          return IconButton(
            padding: EdgeInsets.all(3),
            icon: Icon(Icons.replay),
            iconSize: 20,
            color: context.blackColor,
            onPressed: () => _player.seek(Duration.zero),
          );
        }
      },
    );
  }
}
