import 'dart:convert';

class MatchStoryRes {
  final int? statusCode;
  final bool? success;
  final MatchedStoryData? data;

  MatchStoryRes({
    this.statusCode,
    this.success,
    this.data,
  });

  MatchStoryRes copyWith({
    int? statusCode,
    bool? success,
    MatchedStoryData? data,
  }) =>
      MatchStoryRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory MatchStoryRes.fromRawJson(String str) =>
      MatchStoryRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MatchStoryRes.fromJson(Map<String, dynamic> json) => MatchStoryRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? null
            : MatchedStoryData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class MatchedStoryData {
  final List<MatchStoryInfo>? items;
  final PageInfo? pageInfo;

  MatchedStoryData({
    this.items,
    this.pageInfo,
  });

  MatchedStoryData copyWith({
    List<MatchStoryInfo>? items,
    PageInfo? pageInfo,
  }) =>
      MatchedStoryData(
        items: items ?? this.items,
        pageInfo: pageInfo ?? this.pageInfo,
      );

  factory MatchedStoryData.fromRawJson(String str) =>
      MatchedStoryData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MatchedStoryData.fromJson(Map<String, dynamic> json) =>
      MatchedStoryData(
        items: json["items"] == null
            ? []
            : List<MatchStoryInfo>.from(
                json["items"]!.map((x) => MatchStoryInfo.fromJson(x))),
        pageInfo: json["pageInfo"] == null
            ? null
            : PageInfo.fromJson(json["pageInfo"]),
      );

  Map<String, dynamic> toJson() => {
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "pageInfo": pageInfo?.toJson(),
      };
}

class MatchStoryInfo {
  final String? storyId;
  final String? userId;
  final DateTime? createdAt;
  final int? expiresAt;
  final String? mediaurl;
  final String? mediaType;
  final String? caption;
  final int? viewCount;
  final List<Author>? author;

  MatchStoryInfo({
    this.storyId,
    this.userId,
    this.createdAt,
    this.expiresAt,
    this.mediaurl,
    this.mediaType,
    this.caption,
    this.viewCount,
    this.author,
  });

  MatchStoryInfo copyWith({
    String? storyId,
    String? userId,
    DateTime? createdAt,
    int? expiresAt,
    String? mediaurl,
    String? mediaType,
    String? caption,
    int? viewCount,
    List<Author>? author,
  }) =>
      MatchStoryInfo(
        storyId: storyId ?? this.storyId,
        userId: userId ?? this.userId,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt ?? this.expiresAt,
        mediaurl: mediaurl ?? this.mediaurl,
        mediaType: mediaType ?? this.mediaType,
        caption: caption ?? this.caption,
        viewCount: viewCount ?? this.viewCount,
        author: author ?? this.author,
      );

  factory MatchStoryInfo.fromRawJson(String str) =>
      MatchStoryInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MatchStoryInfo.fromJson(Map<String, dynamic> json) => MatchStoryInfo(
        storyId: json["storyId"],
        userId: json["userId"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        expiresAt: json["expiresAt"],
        mediaurl: json["mediaurl"],
        mediaType: json["mediaType"],
        caption: json["caption"],
        viewCount: json["viewCount"],
        author: json["author"] == null
            ? []
            : List<Author>.from(json["author"]!.map((x) => Author.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "storyId": storyId,
        "userId": userId,
        "createdAt": createdAt?.toIso8601String(),
        "expiresAt": expiresAt,
        "mediaurl": mediaurl,
        "mediaType": mediaType,
        "caption": caption,
        "viewCount": viewCount,
        "author": author == null
            ? []
            : List<dynamic>.from(author!.map((x) => x.toJson())),
      };
}

class Author {
  final String? id;
  final String? name;
  final String? profileImg;

  Author({
    this.id,
    this.name,
    this.profileImg,
  });

  Author copyWith({
    String? id,
    String? name,
    String? profileImg,
  }) =>
      Author(
        id: id ?? this.id,
        name: name ?? this.name,
        profileImg: profileImg ?? this.profileImg,
      );

  factory Author.fromRawJson(String str) => Author.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Author.fromJson(Map<String, dynamic> json) => Author(
        id: json["\u0024id"],
        name: json["name"],
        profileImg: json["profileImg"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "name": name,
        "profileImg": profileImg,
      };
}

class PageInfo {
  final String? cursorNext;
  final int? count;

  PageInfo({
    this.cursorNext,
    this.count,
  });

  PageInfo copyWith({
    String? cursorNext,
    int? count,
  }) =>
      PageInfo(
        cursorNext: cursorNext ?? this.cursorNext,
        count: count ?? this.count,
      );

  factory PageInfo.fromRawJson(String str) =>
      PageInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PageInfo.fromJson(Map<String, dynamic> json) => PageInfo(
        cursorNext: json["cursorNext"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "cursorNext": cursorNext,
        "count": count,
      };
}
