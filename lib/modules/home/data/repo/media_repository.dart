import 'dart:io';

import 'package:photo_manager/photo_manager.dart';
import 'package:swipe/modules/home/data/model/media_entity.dart';

enum FileType { recent, photo, video }

abstract class MediaRepository {
  Future<MediaModel?>? fetchMedia(FileType selectionType);
  Future<List<File>> convertToFiles(List<AssetEntity> entities);
  Future<List<AssetEntity>> loadAssets({
    required AssetPathEntity path,
    required int startIndex,
    required int endIndex,
  });
}
