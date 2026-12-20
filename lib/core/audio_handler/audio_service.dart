import 'dart:io' as io;

import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:swipe/config/theme/app_theme.dart';
import 'package:swipe/core/image_handler/image_service.dart';
import 'package:swipe/core/local_data/cache_manager.dart';
import 'package:swipe/core/utils/core_utils_exporter.dart';
import 'package:swipe/cores/others/logger_service.dart';

enum AudioPaths { file, url, asset }

// Riverpod provider
final audioServiceProvider = Provider<AudioService>((ref) {
  return AudioService(
    cacheManager: ref.read(cacheManagerProvider),
    imageService: ref.read(localImageServiceProvider),
  );
});

class AudioService {
  final AudioPlayer _audioPlayer = AudioPlayer();
  final RecorderController _recorderController = RecorderController();
  final MyCacheManager _cacheManager;
  final LocalImageService _imageService;

  AudioService({
    required MyCacheManager cacheManager,
    required LocalImageService imageService,
  })  : _cacheManager = cacheManager,
        _imageService = imageService;

  // --------------------
  // PLAYBACK
  // --------------------
  Future<void> playAudio(String itemPath, AudioPaths audioPath) async {
    try {
      switch (audioPath) {
        case AudioPaths.file:
          await _audioPlayer.setAudioSource(AudioSource.file(itemPath));
          break;
        case AudioPaths.url:
          await _audioPlayer
              .setAudioSource(AudioSource.uri(Uri.parse(itemPath)));
          break;
        case AudioPaths.asset:
          await _audioPlayer.setAudioSource(AudioSource.asset(itemPath));
          break;
      }
      await _audioPlayer.play();
    } catch (e, st) {
      log.d('Error playing audio: $e\n$st');
    }
  }

  Future<void> stopAudio() async {
    await _audioPlayer.stop();
  }

  // --------------------
  // CACHING
  // --------------------
  Future<bool> isAudioCached(String url) async {
    final key = getAudioName(url);
    final cachedFile = await _cacheManager.getFileFromCache(key);
    return cachedFile != null;
  }

  Future<FileInfo?> getCachedAudio(String url) async {
    final key = getAudioName(url);
    return await _cacheManager.getFileFromCache(key);
  }

  Future<io.File?> cacheAudioFile(String audioIdOrUrl) async {
    try {
      final fileName = getAudioName(audioIdOrUrl);
      String? filePath;

      if (_isAppwriteFileId(audioIdOrUrl)) {
        filePath = await HelperFunctions.downloadFile(
          fileId: audioIdOrUrl,
          fileName: "$fileName.aac",
        );
      } else {
        filePath = await _imageService.downloadPublicImage(
          url: audioIdOrUrl,
          fileName: "$fileName.aac",
        );
      }

      // Store using correct cache manager method
      await _cacheManager.putFile(
        fileName,
        await io.File(filePath!).readAsBytes(),
        fileExtension: "aac",
      );
      return io.File(filePath);
    } catch (e, st) {
      log.d('Error caching audio: $e\n$st');
      return null;
    }
  }

  String getAudioName(String audioUrl) {
    if (_isAppwriteFileId(audioUrl)) {
      return "audioFile_$audioUrl";
    }
    final parts = audioUrl.split('files/').last.split('/');
    return "audioFile_${parts.first}";
  }

  bool _isAppwriteFileId(String id) => !id.startsWith("http");

  // --------------------
  // RECORDING
  // --------------------
  Future<io.File?> recordAudio() async {
    final tempDir = await getTemporaryDirectory();
    try {
      final tempFilePath =
          '${tempDir.path}/audio_recording_${DateTime.now().millisecondsSinceEpoch}.aac';
      await _recorderController.record(path: tempFilePath);
      return null; // File only exists after stop
    } catch (e, st) {
      log.d('Error starting recording: $e\n$st');
      return null;
    }
  }

  Future<io.File?> stopRecordingAndGetFile() async {
    try {
      final recordedFilePath = await _recorderController.stop();
      if (recordedFilePath != null) {
        return io.File(recordedFilePath);
      }
    } catch (e) {
      log.d('Error stopping recording: $e');
    }
    return null;
  }

  Future<void> pauseRecording() async {
    try {
      await _recorderController.pause();
    } catch (_) {}
  }

  Future<void> resumeRecording() async {
    try {
      await _recorderController.record();
    } catch (_) {}
  }

  Future<bool> requestPermission() async {
    return await _recorderController.checkPermission();
  }

  RecorderController getRecorderController() => _recorderController;
  // --------------------
  // WAVEFORM UI
  // --------------------
  Widget getAudioWaveform(
    BuildContext context, {
    RecorderController? audioController,
    double? height,
    double? width,
  }) {
    return AudioWaveforms(
      recorderController: audioController ?? _recorderController,
      padding: const EdgeInsets.only(left: 10),
      margin: EdgeInsets.zero,
      enableGesture: true,
      size: Size(width ?? 100, height ?? 20),
      waveStyle: WaveStyle(
        showBottom: false,
        backgroundColor: Colors.transparent,
        waveColor: context.purpleColor,
        waveCap: StrokeCap.round,
        middleLineThickness: 1,
        extendWaveform: true,
        showDurationLabel: false,
        middleLineColor: Colors.transparent,
      ),
    );
  }

  void dispose() {
    _audioPlayer.dispose();
    _recorderController.dispose();
  }
}
