import 'dart:convert';

class AudioModel {
  final int? statusCode;
  final bool? success;
  final List<AudioDocument>? documents;
  final int? total;
  final String? nextCursor;

  AudioModel({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  AudioModel copyWith({
    int? statusCode,
    bool? success,
    List<AudioDocument>? documents,
    int? total,
    String? nextCursor,
  }) =>
      AudioModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory AudioModel.fromRawJson(String str) =>
      AudioModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AudioModel.fromJson(Map<String, dynamic> json) => AudioModel(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<AudioDocument>.from(
                json["documents"]!.map((x) => AudioDocument.fromJson(x))),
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

class AudioDocument {
  final String? id;
  final String? userId;
  final String? fileId;
  final String? promptQuestion;

  AudioDocument({
    this.id,
    this.userId,
    this.fileId,
    this.promptQuestion,
  });

  AudioDocument copyWith({
    String? id,
    String? userId,
    String? fileId,
    String? promptQuestion,
  }) =>
      AudioDocument(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        fileId: fileId ?? this.fileId,
        promptQuestion: promptQuestion ?? this.promptQuestion,
      );

  factory AudioDocument.fromRawJson(String str) =>
      AudioDocument.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AudioDocument.fromJson(Map<String, dynamic> json) => AudioDocument(
        id: json["\u0024id"],
        userId: json["userId"],
        fileId: json["fileId"],
        promptQuestion: json["promptQuestion"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "userId": userId,
        "fileId": fileId,
        "promptQuestion": promptQuestion,
      };
}
