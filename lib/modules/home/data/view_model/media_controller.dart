import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:swipe/core/image_handler/image_service.dart';
import 'package:swipe/modules/home/data/impl/media_repo_impl.dart';
import 'package:swipe/modules/home/data/model/media_entity.dart';
import 'package:swipe/modules/home/data/repo/media_repository.dart';

final activeStatusFileType = StateProvider<FileType>(
  (_) => FileType.recent,
);

final mediaControllerProvider =
    StateNotifierProvider<MediaController, MediaControlState>((ref) {
  final repository = ref.read(mediaRepositoryProvider);
  final imageService = ref.read(localImageServiceProvider);
  return MediaController(repository, ref, imageService);
});

final mediaRepositoryProvider = Provider(
  (ref) => MediaRepositoryImpl(),
);

class MediaController extends StateNotifier<MediaControlState> {
  final MediaRepository _repository;
  final LocalImageService imageService;
  final Ref ref;
  // final Map<FileType, List<MediaModel>> _cache = {}; // Cache to store assets by FileType

  MediaController(this._repository, this.ref, this.imageService)
      : super(MediaControlState());

  void updateMediaState(Map<String, dynamic> data) {
    // Retrieve the current list of media assets or initialize as an empty list
    final List<MediaModel?> updatedAssets = state.assetBox ?? [];

    // Check if the 'assets' key exists in the input data
    if (data.containsKey('assets')) {
      final MediaModel? newAssetInfo = data['assets'];
      bool isTypeFound = false;

      for (var existingMedia in updatedAssets) {
        // Check if the existing media type matches the new asset's type
        if (existingMedia?.type == newAssetInfo?.type) {
          isTypeFound = true;

          if (data['isUpdatingAsset'] == true) {
            existingMedia?.assets.addAll(newAssetInfo?.assets ?? []);
          } else {
            // Update the existing media at the correct index
            final int index = updatedAssets.indexOf(existingMedia);
            updatedAssets[index] = newAssetInfo;
          }

          break; // Exit the loop since the type is found
        }
      }

      // If no matching type was found, add the new asset to the list
      if (!isTypeFound) {
        updatedAssets.add(newAssetInfo);
      }
    }

    // Update the state with the modified asset list and optional loading flag
    state = state.copyWith(
      assetBox: updatedAssets,
      isLoading: data['isLoading'] ?? state.isLoading,
    );
  }

  Future<void> loadMedia(FileType fileType) async {
    // Check if the media for the requested fileType is already cached
    for (var assetInfo in state.assetBox ?? <MediaModel>[]) {
      if (assetInfo?.type == fileType.name) {
        return;
      }
    }

    updateMediaState({"isLoading": true});
    final MediaModel? media = await _repository.fetchMedia(fileType);

    updateMediaState({
      "isLoading": false,
      "assets": media,
    });
  }

  @override
  void dispose() {
    // _cache.clear();
    super.dispose();
  }
}

class MediaControlState {
  final List<MediaModel?>? assetBox;
  final bool? isLoading;

  MediaControlState({
    this.assetBox,
    this.isLoading,
  });

  MediaControlState copyWith({
    List<MediaModel?>? assetBox,
    bool? isLoading,
  }) {
    return MediaControlState(
      isLoading: isLoading ?? this.isLoading,
      assetBox: assetBox ?? this.assetBox,
    );
  }
}

/// Represents the valid media types supported by the API.
enum MediaType {
  text,
  photo,
  audio,
  video,
}

extension MediaTypeX on MediaType {
  /// Converts enum to backend-expected string value.
  String get value {
    switch (this) {
      case MediaType.text:
        return 'text';
      case MediaType.photo:
        return 'photo';
      case MediaType.audio:
        return 'audio';
      case MediaType.video:
        return 'video';
    }
  }

  /// Creates [MediaType] from string safely.
  static MediaType fromString(String type) {
    switch (type.toLowerCase()) {
      case 'text':
        return MediaType.text;
      case 'photo':
        return MediaType.photo;
      case 'audio':
        return MediaType.audio;
      case 'video':
        return MediaType.video;
      default:
        throw ArgumentError(
          "Invalid media type: '$type'. Expected one of 'text', 'photo', 'audio', 'video'.",
        );
    }
  }
}
