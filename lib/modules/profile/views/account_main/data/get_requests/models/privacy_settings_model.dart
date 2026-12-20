import 'dart:convert';

PrivacySettingsModel privacySettingsModelFromJson(String str) =>
    PrivacySettingsModel.fromJson(json.decode(str));

String privacySettingsModelToJson(PrivacySettingsModel data) =>
    json.encode(data.toJson());

class PrivacySettingsModel {
  PrivacySettingsInfo? data;

  PrivacySettingsModel({
    this.data,
  });

  factory PrivacySettingsModel.fromJson(Map<String, dynamic> json) =>
      PrivacySettingsModel(
        data: json["data"] == null
            ? null
            : PrivacySettingsInfo.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "data": data?.toJson(),
      };
}

class PrivacySettingsInfo {
  String? id;
  bool? hideProfile;
  bool? highAge;
  bool? isLoading;
  bool? hideLocation;
  bool? hideGoals;
  bool? hideSocials;
  bool? onlyVerifiedMatch;
  DateTime? createdAt;
  DateTime? updatedAt;

  PrivacySettingsInfo({
    this.id,
    this.hideProfile,
    this.highAge,
    this.hideLocation,
    this.isLoading,
    this.hideGoals,
    this.hideSocials,
    this.onlyVerifiedMatch,
    this.createdAt,
    this.updatedAt,
  });

  factory PrivacySettingsInfo.fromJson(Map<String, dynamic> json) =>
      PrivacySettingsInfo(
        id: json["\u0024id"],
        hideProfile: json["hide_profile"],
        highAge: json["high_age"],
        hideLocation: json["hide_location"],
        hideGoals: json["hide_goals"],
        hideSocials: json["hide_socials"],
        onlyVerifiedMatch: json["only_verified_match"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "hide_profile": hideProfile,
        "high_age": highAge,
        "hide_location": hideLocation,
        "isLoading": isLoading,
        "hide_goals": hideGoals,
        "hide_socials": hideSocials,
        "only_verified_match": onlyVerifiedMatch,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };

  PrivacySettingsInfo copyWith({
    String? id,
    bool? hideProfile,
    bool? highAge,
    bool? hideLocation,
    bool? hideGoals,
    bool? isLoading,
    bool? hideSocials,
    bool? onlyVerifiedMatch,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      PrivacySettingsInfo(
        id: id ?? this.id,
        hideProfile: hideProfile ?? this.hideProfile,
        highAge: highAge ?? this.highAge,
        hideLocation: hideLocation ?? this.hideLocation,
        hideGoals: hideGoals ?? this.hideGoals,
        hideSocials: hideSocials ?? this.hideSocials,
        isLoading: isLoading ?? this.isLoading,
        onlyVerifiedMatch: onlyVerifiedMatch ?? this.onlyVerifiedMatch,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );
}
