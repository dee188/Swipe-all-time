import 'dart:convert';

StoryViewers storyViewersFromJson(String str) =>
    StoryViewers.fromJson(json.decode(str));

String storyViewersToJson(StoryViewers data) => json.encode(data.toJson());

class StoryViewers {
  final List<StoryViewersInfo>? stories;

  StoryViewers({
    this.stories,
  });

  factory StoryViewers.fromJson(Map<String, dynamic> json) => StoryViewers(
        stories: json["stories"] == null
            ? []
            : List<StoryViewersInfo>.from(
                json["stories"]!.map((x) => StoryViewersInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "stories": stories == null
            ? []
            : List<dynamic>.from(stories!.map((x) => x.toJson())),
      };
}

class StoryViewersInfo {
  final String? id;
  final String? fullName;
  final String? profileImg;
  final int? viewedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  StoryViewersInfo({
    this.id,
    this.fullName,
    this.profileImg,
    this.viewedAt,
    this.createdAt,
    this.updatedAt,
  });

  factory StoryViewersInfo.fromJson(Map<String, dynamic> json) =>
      StoryViewersInfo(
        id: json["\u0024id"],
        fullName: json["full_name"],
        profileImg: json["profile_img"],
        viewedAt: json["viewed_at"],
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "full_name": fullName,
        "profile_img": profileImg,
        "viewed_at": viewedAt,
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
      };
}
