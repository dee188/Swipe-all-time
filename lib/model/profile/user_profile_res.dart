import 'dart:convert';

class UserProfileModel {
  final int? statusCode;
  final bool? success;
  final List<ProfileData>? data;

  UserProfileModel({
    this.statusCode,
    this.success,
    this.data,
  });

  UserProfileModel copyWith({
    int? statusCode,
    bool? success,
    List<ProfileData>? data,
  }) =>
      UserProfileModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory UserProfileModel.fromRawJson(String str) =>
      UserProfileModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      UserProfileModel(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<ProfileData>.from(
                json["data"]!.map((x) => ProfileData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class ProfileData {
  final String? id;
  final String? username;
  final String? religion;
  final String? drinking;
  final String? smoking;
  final List<String>? communicationStyle;
  final String? relationshipIntention;
  final List<String>? interests;
  final String? fitnessLevel;
  final List<String>? dealBreakers;
  final String? politicalViews;
  final List<String>? importantValues;
  final String? profileCompletion; // ✅ New field

  ProfileData({
    this.id,
    this.username,
    this.religion,
    this.drinking,
    this.smoking,
    this.communicationStyle,
    this.relationshipIntention,
    this.interests,
    this.fitnessLevel,
    this.dealBreakers,
    this.politicalViews,
    this.importantValues,
    this.profileCompletion,
  });

  ProfileData copyWith({
    String? id,
    String? username,
    String? religion,
    String? drinking,
    String? smoking,
    List<String>? communicationStyle,
    String? relationshipIntention,
    List<String>? interests,
    String? fitnessLevel,
    List<String>? dealBreakers,
    String? politicalViews,
    List<String>? importantValues,
    String? profileCompletion,
  }) =>
      ProfileData(
        id: id ?? this.id,
        username: username ?? this.username,
        religion: religion ?? this.religion,
        drinking: drinking ?? this.drinking,
        smoking: smoking ?? this.smoking,
        communicationStyle: communicationStyle ?? this.communicationStyle,
        relationshipIntention:
            relationshipIntention ?? this.relationshipIntention,
        interests: interests ?? this.interests,
        fitnessLevel: fitnessLevel ?? this.fitnessLevel,
        dealBreakers: dealBreakers ?? this.dealBreakers,
        politicalViews: politicalViews ?? this.politicalViews,
        importantValues: importantValues ?? this.importantValues,
        profileCompletion: profileCompletion ?? this.profileCompletion,
      );

  factory ProfileData.fromRawJson(String str) =>
      ProfileData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ProfileData.fromJson(Map<String, dynamic> json) => ProfileData(
        id: json["\u0024id"],
        religion: json["religion"],
        drinking: json["drinking"],
        smoking: json["smoking"],
        communicationStyle: json["communicationStyle"] == null
            ? []
            : List<String>.from(json["communicationStyle"]!.map((x) => x)),
        relationshipIntention: json["relationshipIntention"],
        interests: json["interests"] == null
            ? []
            : List<String>.from(json["interests"]!.map((x) => x)),
        fitnessLevel: json["fitnessLevel"],
        dealBreakers: json["dealBreakers"] == null
            ? []
            : List<String>.from(json["dealBreakers"]!.map((x) => x)),
        politicalViews: json["politicalViews"],
        importantValues: json["importantValues"] == null
            ? []
            : List<String>.from(json["importantValues"]!.map((x) => x)),
        profileCompletion: json["profileCompletion"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "religion": religion,
        "drinking": drinking,
        "smoking": smoking,
        "communicationStyle": communicationStyle == null
            ? []
            : List<dynamic>.from(communicationStyle!.map((x) => x)),
        "relationshipIntention": relationshipIntention,
        "interests": interests == null
            ? []
            : List<dynamic>.from(interests!.map((x) => x)),
        "fitnessLevel": fitnessLevel,
        "dealBreakers": dealBreakers == null
            ? []
            : List<dynamic>.from(dealBreakers!.map((x) => x)),
        "politicalViews": politicalViews,
        "importantValues": importantValues == null
            ? []
            : List<dynamic>.from(importantValues!.map((x) => x)),
        "profileCompletion": profileCompletion,
      };
}
