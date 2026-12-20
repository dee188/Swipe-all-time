import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:flutter/material.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/api_handler/constants.dart';
import 'package:swipe/core/utils/helper_functions.dart';
import 'package:swipe/core/utils/providers/context_contants.dart';
import 'package:swipe/core/utils/toast_service.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/authentication/domain/view_model/upload_provider.dart';
import 'package:swipe/modules/profile/view_model/profile_view_model.dart';

import 'audio_info_state.dart';
import 'audio_service.dart';

final audioPlayerProvider =
    StateNotifierProvider<AudioPlayerNotifier, AudioInfoState>((ref) {
  final audioService = ref.read(audioServiceProvider);
  return AudioPlayerNotifier(audioService, ref);
});

class AudioPlayerNotifier extends StateNotifier<AudioInfoState> {
  final Ref ref;
  final AudioService _audioService;

  AudioPlayerNotifier(this._audioService, this.ref)
      : super(AudioInfoState(playingId: ""));

  void updateAudioState(Map<String, dynamic> data) {
    final updatedAudioCentricRecords = {...?state.audioCentricRecords};

    if (data.containsKey('audioCentric')) {
      final newCentric = data['audioCentric'] as Map<String?, String?>;
      log.d("Updated audioCentric: $newCentric");
      newCentric.forEach((key, value) {
        if (key != null && value != null) {
          updatedAudioCentricRecords[key] = value;
        }
      });
    }

    state = state.copyWith(
      audioCentricRecords: updatedAudioCentricRecords.isNotEmpty
          ? updatedAudioCentricRecords
          : state.audioCentricRecords,
      isRecording: data['isRecording'] ?? state.isRecording,
      playingId: data['playingId'] ?? state.playingId,
      currentPlayingFile:
          data['currentPlayingFile'] ?? state.currentPlayingFile,
      recordingErrorMessage:
          data['recordingErrorMessage'] ?? state.recordingErrorMessage,
      recordingTime: data['recordingTime'] ?? state.recordingTime,
      currentRecordingValue:
          data['currentRecordingValue'] ?? state.currentRecordingValue,
      recordingState: data['recordingState'] ?? state.recordingState,
      recordingPath: data['recordingPath'] ?? state.recordingPath,
    );
  }

  Future<void> playAudio() async {
    if (state.recordingPath == null) return;

    final controller = await preparePlayer(
      filePath: state.recordingPath!,
      isUrl: false,
      noOfSamples: 120,
    );

    await controller.startPlayer();
  }

  Widget getRecordingWidget() {
    return _audioService.getAudioWaveform(Get.context!);
  }

  void _registerRecordDurationUpdate() {
    final recorderController = _audioService.getRecorderController();
    recorderController.onCurrentDuration.listen((duration) {
      final minutes =
          duration.inMinutes.remainder(60).toString().padLeft(2, '0');
      final seconds =
          duration.inSeconds.remainder(60).toString().padLeft(2, '0');
      final formattedTime = "$minutes:$seconds";

      updateAudioState({"recordingTime": formattedTime});
    });
  }

  Future<void> startRecording() async {
    try {
      final havePermission = await _audioService.requestPermission();

      if (!havePermission) {
        updateAudioState({
          "recordingErrorMessage": "Permission denied.",
          "isRecording": false,
          "recordingState": RecordingState.idle,
        });
        return;
      }

      await _audioService.recordAudio();
      updateAudioState({
        "isRecording": true,
        "recordingState": RecordingState.recording,
        "recordingTime": "00:00",
      });

      _registerRecordDurationUpdate();
    } catch (e) {
      updateAudioState({
        "recordingErrorMessage": "Failed to start recording: $e",
        "isRecording": false,
        "recordingState": RecordingState.idle,
      });
    }
  }

  Future<void> pauseRecording() async {
    await _audioService.pauseRecording();
    updateAudioState({
      "isRecording": false,
      "recordingState": RecordingState.paused,
    });
  }

  Future<void> resumeRecording() async {
    await _audioService.resumeRecording();
    updateAudioState({
      "isRecording": true,
      "recordingState": RecordingState.recording,
    });
  }

  Future<void> stopRecording() async {
    log.d("Stopping recording...");
    final audioPath = await _audioService.stopRecordingAndGetFile();

    if (audioPath == null) {
      updateAudioState({
        "recordingErrorMessage": "No audio was recorded.",
        "isRecording": false,
        "recordingState": RecordingState.idle,
      });
      return;
    }

    updateAudioState({
      "isRecording": false,
      "recordingState": RecordingState.completed,
      "recordingPath": audioPath,
    });
    log.d("Recording stopped: $audioPath");
  }

  Future<PlayerController> preparePlayer({
    required String filePath,
    required bool isUrl,
    int? noOfSamples,
  }) async {
    final playerController = PlayerController();

    if (isUrl) {
      final cachedFileInfo = await _audioService.getCachedAudio(filePath);
      if (cachedFileInfo != null) {
        return _initializePlayer(
          playerController,
          cachedFileInfo.file.path,
          noOfSamples: noOfSamples,
        );
      }

      final cachedResult = await _audioService.cacheAudioFile(filePath);
      if (cachedResult != null) {
        return _initializePlayer(
          playerController,
          cachedResult.path,
          noOfSamples: noOfSamples,
        );
      }

      throw Exception("Failed to initialize audio file.");
    }

    return _initializePlayer(
      playerController,
      filePath,
      noOfSamples: noOfSamples,
    );
  }

  Future<PlayerController> _initializePlayer(
    PlayerController controller,
    String path, {
    int? noOfSamples,
  }) async {
    await controller.preparePlayer(
      path: path,
      shouldExtractWaveform: true,
      volume: 1,
      noOfSamples: noOfSamples ?? 100,
    );
    return controller;
  }

  void deleteRecentRecording() {
    updateAudioState({
      "recordingPath": null,
      "recordingErrorMessage": null,
      "recordingState": RecordingState.idle,
      "recordingTime": "00:00",
      "currentRecordingValue": null,
    });
  }

  Future<void> saveRecording() async {
    if (state.recordingPath == null) {
      updateAudioState({"recordingErrorMessage": "No recording to save."});
      return;
    }

    final audioInfo = ref
        .read(profileViewModelProvider)
        .profileDetails
        ?.audios
        ?.firstWhereOrNull((audio) => audio.topic == "How to say my name");

    await _uploadToServer(
      XFile(state.recordingPath!, name: "How to say my name"),
      isUpdating: state.currentRecordingValue?.isNotEmpty ?? false,
      audioUrl: audioInfo?.url,
    );

    updateAudioState({
      "audioCentric": {
        "How to say my name": state.recordingPath,
      },
      "currentRecordingValue": "",
      "currentPlayingFile": "",
      "recordingErrorMessage": "",
      "recordingState": RecordingState.idle,
      "recordingTime": "00:00",
    });

    ToastNotification.showSimpleNotification(title: "Audio saved successfully");
    Get.close(1);
  }

  String getAudioUrl(String bucketId, String projectId, String fileId) {
    return "https://cloud.appwrite.io/v1/storage/buckets/$bucketId/files/$fileId/view?project=$projectId";
  }

  void changePlayingFile(String fileId) {
    updateAudioState({"playingId": fileId});
  }

  Future<void> _uploadToServer(
    XFile audioFile, {
    String? audioUrl,
    required bool isUpdating,
  }) async {
    final uploadNotifier = ref.read(uploadProvider.notifier);
    final notifier = ref.read(profileViewModelProvider.notifier);
    final context = ref.read(globalBuildContextProvider)!;
    final oldFileId = HelperFunctions.extractFileId(audioUrl ?? '');
    final profileState = ref.read(profileViewModelProvider);
    final item = profileState.profileDetails?.collections?.firstWhereOrNull(
      (item) => item.fileId == oldFileId,
    );
    final res = await uploadNotifier.uploadFile(
      files: [audioFile],
      bucketId: ApiConstants.audioBucketId,
      audioFileName: "How to say my name",
    );

    if (res == null) return;

    final fileId = res["\u0024id"];

    if (audioUrl != null) {
      // Updating existing audio
      if (context.mounted) {
        log.d('Current Update Value: ${state.currentRecordingValue}');

        await notifier.updateAudio(
          fileId: fileId,
          docId: item!.documentId!,
          promptQuestion: state.currentRecordingValue ?? res["audioTopic"],
        );
      }
    } else {
      // Creating new audio
      if (context.mounted) {
        log.d('Current Value: ${state.currentRecordingValue}');
        await notifier.createAudio(
          fileId: fileId,
          promptQuestion: state.currentRecordingValue ?? res["audioTopic"],
        );
      }
    }
  }
}
