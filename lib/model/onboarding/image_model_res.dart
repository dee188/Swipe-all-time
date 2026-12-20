import 'dart:convert';

class ImageModelResponse {
  final int? statusCode;
  final bool? success;
  final List<ImageDocuments>? documents;
  final int? total;
  final String? nextCursor;

  ImageModelResponse({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  ImageModelResponse copyWith({
    int? statusCode,
    bool? success,
    List<ImageDocuments>? documents,
    int? total,
    String? nextCursor,
  }) =>
      ImageModelResponse(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory ImageModelResponse.fromRawJson(String str) =>
      ImageModelResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ImageModelResponse.fromJson(Map<String, dynamic> json) =>
      ImageModelResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<ImageDocuments>.from(
                json["documents"]!.map((x) => ImageDocuments.fromJson(x))),
        total: json["total"],
        nextCursor: json["nextCursor"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "documents": documents == null
            ? []
            : List<dynamic>.from(documents!.map((x) => x.toJson())),
        "total": total,
        "nextCursor": nextCursor,
      };
}

class ImageDocuments {
  final String? id;
  final String? userId;
  final String? fileId;
  final String? fileUrl;

  ImageDocuments({
    this.id,
    this.userId,
    this.fileId,
    this.fileUrl,
  });

  ImageDocuments copyWith({
    String? id,
    String? userId,
    String? fileId,
    String? fileUrl,
  }) =>
      ImageDocuments(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        fileId: fileId ?? this.fileId,
        fileUrl: fileUrl ?? this.fileUrl,
      );

  factory ImageDocuments.fromRawJson(String str) =>
      ImageDocuments.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ImageDocuments.fromJson(Map<String, dynamic> json) => ImageDocuments(
        id: json["\u0024id"],
        userId: json["userId"],
        fileId: json["fileId"],
        fileUrl: json["fileUrl"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "userId": userId,
        "fileId": fileId,
        "fileUrl": fileUrl,
      };
}
