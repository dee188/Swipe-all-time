import 'dart:io';

import 'package:photo_manager/photo_manager.dart';
import 'package:swipe/cores/others/logger_service.dart';
import 'package:swipe/modules/home/data/model/media_entity.dart';
import 'package:swipe/modules/home/data/repo/media_repository.dart';

class MediaRepositoryImpl implements MediaRepository {
  @override
  Future<MediaModel?>? fetchMedia(FileType selectionType) async {
    try {
      final permission = await PhotoManager.requestPermissionExtend();
      if (permission.isAuth) {
        RequestType assetType = selectionType.name == "recent"
            ? (RequestType.image | RequestType.video)
            : selectionType.name == "photo"
                ? RequestType.image
                : RequestType.video;
        final paths = await PhotoManager.getAssetPathList(type: assetType);

        if (paths.isNotEmpty) {
          final AssetPathEntity firstPath = paths[0];
          final totalAssets =
              await firstPath.assetCountAsync; // Get the total number of assets
          List<AssetEntity> assetList = await loadAssets(
            path: firstPath,
            startIndex: 0,
            endIndex: totalAssets > 20 ? 20 : totalAssets,
          );
          return MediaModel(
            assets: assetList,
            assetPath: firstPath,
            type: selectionType.name,
            size: totalAssets,
          );
        } else {
          return MediaModel(
            type: selectionType.name,
            size: 0,
            assets: [],
            assetPath: null,
          );
        }
      }
    } catch (e) {
      log.d(":::::: These asre the error value ::: $e");
      return null;
    }
    return null;
  }

  @override
  Future<List<AssetEntity>> loadAssets({
    required AssetPathEntity path,
    required int startIndex,
    required int endIndex,
  }) async {
    return await path.getAssetListRange(
      start: startIndex,
      end: endIndex,
    );
  }

  @override
  Future<List<File>> convertToFiles(List<AssetEntity> entities) async {
    List<File> files = [];
    for (AssetEntity entity in entities) {
      final file = await entity.file;
      files.add(file!);
    }
    return files;
  }
}
