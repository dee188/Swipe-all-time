import 'dart:convert';

class MyStoryRes {
  final int? statusCode;
  final bool? success;
  final MyStoryData? data;

  MyStoryRes({
    this.statusCode,
    this.success,
    this.data,
  });

  MyStoryRes copyWith({
    int? statusCode,
    bool? success,
    MyStoryData? data,
  }) =>
      MyStoryRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory MyStoryRes.fromRawJson(String str) =>
      MyStoryRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MyStoryRes.fromJson(Map<String, dynamic> json) => MyStoryRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null ? null : MyStoryData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class MyStoryData {
  final List<StoryInfo>? items;
  final PageInfo? pageInfo;

  MyStoryData({
    this.items,
    this.pageInfo,
  });

  MyStoryData copyWith({
    List<StoryInfo>? items,
    PageInfo? pageInfo,
  }) =>
      MyStoryData(
        items: items ?? this.items,
        pageInfo: pageInfo ?? this.pageInfo,
      );

  factory MyStoryData.fromRawJson(String str) =>
      MyStoryData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MyStoryData.fromJson(Map<String, dynamic> json) => MyStoryData(
        items: json["items"] == null
            ? []
            : List<StoryInfo>.from(
                json["items"]!.map((x) => StoryInfo.fromJson(x))),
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

class StoryInfo {
  final String? storyId;
  final DateTime? createdAt;
  final int? expiresAt;
  final String? mediaurl;
  final String? mediaType;
  final String? caption;
  final int? viewCount;
  final List<User>? user;

  StoryInfo({
    this.storyId,
    this.createdAt,
    this.expiresAt,
    this.mediaurl,
    this.mediaType,
    this.caption,
    this.viewCount,
    this.user,
  });

  StoryInfo copyWith({
    String? storyId,
    DateTime? createdAt,
    int? expiresAt,
    String? mediaurl,
    String? mediaType,
    String? caption,
    int? viewCount,
    List<User>? user,
  }) =>
      StoryInfo(
        storyId: storyId ?? this.storyId,
        createdAt: createdAt ?? this.createdAt,
        expiresAt: expiresAt ?? this.expiresAt,
        mediaurl: mediaurl ?? this.mediaurl,
        mediaType: mediaType ?? this.mediaType,
        caption: caption ?? this.caption,
        viewCount: viewCount ?? this.viewCount,
        user: user ?? this.user,
      );

  factory StoryInfo.fromRawJson(String str) =>
      StoryInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory StoryInfo.fromJson(Map<String, dynamic> json) => StoryInfo(
        storyId: json["storyId"],
        createdAt: json["createdAt"] == null
            ? null
            : DateTime.parse(json["createdAt"]),
        expiresAt: json["expiresAt"],
        mediaurl: json["mediaurl"],
        mediaType: json["mediaType"],
        caption: json["caption"],
        viewCount: json["viewCount"],
        user: json["user"] == null
            ? []
            : List<User>.from(json["user"]!.map((x) => User.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "storyId": storyId,
        "createdAt": createdAt?.toIso8601String(),
        "expiresAt": expiresAt,
        "mediaurl": mediaurl,
        "mediaType": mediaType,
        "caption": caption,
        "viewCount": viewCount,
        "user": user == null
            ? []
            : List<dynamic>.from(user!.map((x) => x.toJson())),
      };
}

class User {
  final String? id;
  final String? name;
  final String? profileImg;

  User({
    this.id,
    this.name,
    this.profileImg,
  });

  User copyWith({
    String? id,
    String? name,
    String? profileImg,
  }) =>
      User(
        id: id ?? this.id,
        name: name ?? this.name,
        profileImg: profileImg ?? this.profileImg,
      );

  factory User.fromRawJson(String str) => User.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory User.fromJson(Map<String, dynamic> json) => User(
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
