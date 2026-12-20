import 'dart:convert';

ImageModel imageModelFromJson(String str) =>
    ImageModel.fromJson(json.decode(str));

String imageModelToJson(ImageModel data) => json.encode(data.toJson());

class ImageModel {
  List<ImageInfo>? data;
  final bool? isLoading;

  ImageModel({
    this.data,
    this.isLoading,
  });

  ImageModel copyWith({
    List<ImageInfo>? data,
    bool? isLoading,
  }) =>
      ImageModel(
        data: data ?? this.data,
        isLoading: isLoading ?? this.isLoading,
      );

  factory ImageModel.fromJson(Map<String, dynamic> json) => ImageModel(
        data: json["data"] == null
            ? []
            : List<ImageInfo>.from(
                json["data"]!.map((x) => ImageInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class ImageInfo {
  String? id;
  String? type;
  String? fileId;
  DateTime? createdAt;
  DateTime? updatedAt;

  ImageInfo({
    this.id,
    this.type,
    this.fileId,
    this.createdAt,
    this.updatedAt,
  });

  ImageInfo copyWith({
    String? id,
    String? type,
    String? fileId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      ImageInfo(
        id: id ?? this.id,
        type: type ?? this.type,
        fileId: fileId ?? this.fileId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  factory ImageInfo.fromJson(Map<String, dynamic> json) => ImageInfo(
        id: json["\u0024id"],
        type: json["type"],
        fileId: json["file_id"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "type": type,
        "file_id": fileId,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
