import 'dart:io';

import 'package:video_player/video_player.dart';

class VideoService {
  late VideoPlayerController _controller;

  Future<void> initialize(String videoUrl) async {
    _controller = VideoPlayerController.file(File(videoUrl),
        videoPlayerOptions: VideoPlayerOptions());
    await _controller.initialize();
    _controller.setLooping(true);
  }

  VideoPlayerController get controller => _controller;

  void play() {
    _controller.play();
  }

  void pause() {
    _controller.pause();
  }

  void dispose() {
    _controller.dispose();
  }
}
