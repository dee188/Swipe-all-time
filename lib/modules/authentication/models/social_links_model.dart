import 'dart:convert';

SocialLinksModel socialLinksModelFromJson(String str) =>
    SocialLinksModel.fromJson(json.decode(str));

String socialLinksModelToJson(SocialLinksModel data) =>
    json.encode(data.toJson());

class SocialLinksModel {
  SocialLinkInfo? data;

  SocialLinksModel({
    this.data,
  });

  SocialLinksModel copyWith({
    SocialLinkInfo? data,
  }) =>
      SocialLinksModel(
        data: data ?? this.data,
      );

  factory SocialLinksModel.fromJson(Map<String, dynamic> json) =>
      SocialLinksModel(
        data:
            json["data"] == null ? null : SocialLinkInfo.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "data": data?.toJson(),
      };
}

class SocialLinkInfo {
  String? id;
  String? facebook;
  String? twitter;
  String? instagram;
  bool? isLoading;
  Map<String, String>? updatedLinks;
  String? portfolio;
  DateTime? createdAt;
  DateTime? updatedAt;

  SocialLinkInfo({
    this.id,
    this.facebook,
    this.twitter,
    this.instagram,
    this.isLoading,
    this.portfolio,
    this.updatedLinks,
    this.createdAt,
    this.updatedAt,
  });

  SocialLinkInfo copyWith({
    String? id,
    String? facebook,
    String? twitter,
    String? instagram,
    bool? isLoading,
    Map<String, String>? updatedLinks,
    String? portfolio,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      SocialLinkInfo(
        id: id ?? this.id,
        facebook: facebook ?? this.facebook,
        twitter: twitter ?? this.twitter,
        instagram: instagram ?? this.instagram,
        updatedLinks: updatedLinks ?? this.updatedLinks,
        portfolio: portfolio ?? this.portfolio,
        isLoading: isLoading ?? this.isLoading,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  factory SocialLinkInfo.fromJson(Map<String, dynamic> json) => SocialLinkInfo(
        id: json["\u0024id"],
        facebook: json["facebook"],
        twitter: json["twitter"],
        instagram: json["instagram"],
        portfolio: json["portfolio"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "facebook": facebook,
        "twitter": twitter,
        "instagram": instagram,
        "portfolio": portfolio,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
