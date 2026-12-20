// import 'dart:io';

import 'package:photo_manager/photo_manager.dart';

class MediaModel {
  final List<AssetEntity> assets;
  final AssetPathEntity? assetPath;
  final int size;
  final String type;

  MediaModel({
    required this.assets,
    this.assetPath,
    required this.type,
    this.size = 0,
  });

  MediaModel copyWith({
    List<AssetEntity>? assets,
    AssetPathEntity? assetPath,
    int? size,
    String? type,
  }) {
    return MediaModel(
      assets: assets ?? this.assets,
      assetPath: assetPath ?? this.assetPath,
      size: size ?? this.size,
      type: type ?? this.type,
    );
  }
}
