import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/cores/others/logger_service.dart';

import '../assets_managment.dart';

enum UploadingProgressType { idle, uploading, completed, failed }

final uploadingProvider =
    StateNotifierProvider<UploadingNotifier, UploadState>((ref) {
  return UploadingNotifier(ref);
});

class UploadingNotifier extends StateNotifier<UploadState> {
  final Ref ref;
  UploadingNotifier(this.ref)
      : super(
          UploadState(
            type: UploadingProgressType.idle,
            progress: 0,
          ),
        );

  void updateState(Map<String, dynamic> data) {
    state = state.copyWith(
      type: data['type'] ?? state.type,
      progress: data['progress'] ?? state.progress,
      errorMessage: data['error'] ?? state.errorMessage,
      fileName: data['file_name'] ?? state.fileName,
    );

    log.d("::::The current state ::: ${state.type}");
  }

  void resetState() {
    state = UploadState(
      type: UploadingProgressType.idle,
      progress: 0,
      errorMessage: null,
      fileName: null,
    );
  }

  String getUploadIcon() {
    switch (state.type) {
      case UploadingProgressType.idle:
        return AppImage.imagePlaceHolder;
      case UploadingProgressType.uploading:
        return getFilePreviewIcon(state.fileName!);
      case UploadingProgressType.completed:
        return AppImage.completedIcon;
      case UploadingProgressType.failed:
        return AppImage.failedIcon;
    }
  }

  String getFilePreviewIcon(String fileName) {
    // Assuming file names are in the format "filename.extension"
    final parts = fileName.split('.');
    final extension = parts.last;
    switch (extension) {
      case 'jpg':
      case 'jpeg':
      case 'webp':
      case 'png':
        return AppImage.imagePlaceHolder;
      case 'aac':
      case 'wav':
      case 'mp3':
        return AppImage.musicIcon;
      case 'mp4':
        return AppImage.movieIcon;
      default:
        return AppImage.pdfIcon;
    }
  }
}

class UploadState {
  final UploadingProgressType type;
  final double progress;
  final String? errorMessage;
  final String? fileName;
  const UploadState({
    required this.type,
    required this.progress,
    this.errorMessage,
    this.fileName,
  });

  UploadState copyWith({
    UploadingProgressType? type,
    double? progress,
    String? errorMessage,
    String? fileName,
  }) =>
      UploadState(
        type: type ?? this.type,
        progress: progress ?? this.progress,
        errorMessage: errorMessage ?? this.errorMessage,
        fileName: fileName ?? this.fileName,
      );
}
