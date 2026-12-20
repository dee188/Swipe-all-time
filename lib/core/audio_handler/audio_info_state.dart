import 'dart:io';

enum RecordingState {
  idle,
  recording,
  completed,
  paused,
}

class AudioInfoState {
  final String? currentPlayingFile;
  final String? recordingErrorMessage;
  final String? recordingTime;
  final String? currentRecordingValue;
  final String? recordingPath;
  final bool? isRecording;
  final String playingId;
  final RecordingState recordingState;
  final Map<String, String>? audioCentricRecords;

  AudioInfoState({
    this.currentPlayingFile,
    this.isRecording,
    this.recordingPath,
    required this.playingId,
    this.recordingErrorMessage,
    this.recordingTime,
    this.audioCentricRecords,
    this.currentRecordingValue,
    this.recordingState = RecordingState.idle,
  });

  AudioInfoState copyWith({
    dynamic currentPlayingFile, // can still pass String
    dynamic recordingErrorMessage,
    dynamic recordingTime, // now can be String, int, Duration
    dynamic currentRecordingValue,
    dynamic recordingPath, // can be String or File
    dynamic playingId,
    bool? isRecording,
    RecordingState? recordingState,
    Map<String, String>? audioCentricRecords,
  }) {
    return AudioInfoState(
      currentPlayingFile: currentPlayingFile is String
          ? currentPlayingFile
          : this.currentPlayingFile,
      isRecording: isRecording ?? this.isRecording,
      playingId: playingId is String ? playingId : this.playingId,
      currentRecordingValue: currentRecordingValue is String
          ? currentRecordingValue
          : this.currentRecordingValue,
      recordingTime:
          _normalizeRecordingTime(recordingTime) ?? this.recordingTime,
      recordingState: recordingState ?? this.recordingState,
      recordingPath:
          _normalizeRecordingPath(recordingPath) ?? this.recordingPath,
      audioCentricRecords: audioCentricRecords ?? this.audioCentricRecords,
      recordingErrorMessage: recordingErrorMessage is String
          ? recordingErrorMessage
          : this.recordingErrorMessage,
    );
  }

  // Convert recordingTime to a String in mm:ss format
  static String? _normalizeRecordingTime(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is int) {
      // Assuming value is seconds
      return _formatDuration(Duration(seconds: value));
    }
    if (value is Duration) {
      return _formatDuration(value);
    }
    return null;
  }

  // Convert File or String to a path String
  static String? _normalizeRecordingPath(dynamic value) {
    if (value == null) return null;
    if (value is String) return value;
    if (value is File) return value.path;
    return null;
  }

  static String _formatDuration(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return "${twoDigits(d.inMinutes)}:${twoDigits(d.inSeconds % 60)}";
  }
}
