import 'dart:convert';

class PostStoryRes {
  final int? statusCode;
  final bool? success;
  final PostStoryData? data;

  PostStoryRes({
    this.statusCode,
    this.success,
    this.data,
  });

  PostStoryRes copyWith({
    int? statusCode,
    bool? success,
    PostStoryData? data,
  }) =>
      PostStoryRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory PostStoryRes.fromRawJson(String str) =>
      PostStoryRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PostStoryRes.fromJson(Map<String, dynamic> json) => PostStoryRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data:
            json["data"] == null ? null : PostStoryData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class PostStoryData {
  final String? storyId;
  final String? userid;
  final String? mediaurl;
  final String? mediaType;
  final String? caption;
  final int? expiresAt;
  final DateTime? createdAt;

  PostStoryData({
    this.storyId,
    this.userid,
    this.mediaurl,
    this.mediaType,
    this.caption,
    this.expiresAt,
    this.createdAt,
  });

  PostStoryData copyWith({
    String? storyId,
    String? userid,
    String? mediaurl,
    String? mediaType,
    String? caption,
    int? expiresAt,
    DateTime? createdAt,
  }) =>
      PostStoryData(
        storyId: storyId ?? this.storyId,
        userid: userid ?? this.userid,
        mediaurl: mediaurl ?? this.mediaurl,
        mediaType: mediaType ?? this.mediaType,
        caption: caption ?? this.caption,
        expiresAt: expiresAt ?? this.expiresAt,
        createdAt: createdAt ?? this.createdAt,
      );

  factory PostStoryData.fromRawJson(String str) =>
      PostStoryData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PostStoryData.fromJson(Map<String, dynamic> json) => PostStoryData(
        storyId: json["storyId"],
        userid: json["userid"],
        mediaurl: json["mediaurl"],
        mediaType: json["mediaType"],
        caption: json["caption"],
        expiresAt: json["expiresAt"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
      );

  Map<String, dynamic> toJson() => {
        "storyId": storyId,
        "userid": userid,
        "mediaurl": mediaurl,
        "mediaType": mediaType,
        "caption": caption,
        "expiresAt": expiresAt,
        "createdAt": createdAt?.toIso8601String(),
      };
}
