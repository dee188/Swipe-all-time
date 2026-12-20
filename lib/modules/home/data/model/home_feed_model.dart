import 'dart:convert';

class HomeFeedModel {
  final bool? success;
  final int? statusCode;
  final List<HomeFeedProfileInfo>? matches;

  HomeFeedModel({
    this.success,
    this.statusCode,
    this.matches,
  });

  HomeFeedModel copyWith({
    bool? success,
    int? statusCode,
    List<HomeFeedProfileInfo>? matches,
  }) =>
      HomeFeedModel(
        success: success ?? this.success,
        statusCode: statusCode ?? this.statusCode,
        matches: matches ?? this.matches,
      );

  factory HomeFeedModel.fromRawJson(String str) =>
      HomeFeedModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory HomeFeedModel.fromJson(Map<String, dynamic> json) => HomeFeedModel(
        success: json["success"],
        statusCode: json["statusCode"],
        matches: json["matches"] == null
            ? []
            : List<HomeFeedProfileInfo>.from(
                json["matches"]!.map((x) => HomeFeedProfileInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "success": success,
        "statusCode": statusCode,
        "matches": matches == null
            ? []
            : List<dynamic>.from(matches!.map((x) => x.toJson())),
      };
}

class HomeFeedProfileInfo {
  final double? score;
  final Metadata? metadata;

  HomeFeedProfileInfo({
    this.score,
    this.metadata,
  });

  HomeFeedProfileInfo copyWith({
    double? score,
    Metadata? metadata,
  }) =>
      HomeFeedProfileInfo(
        score: score ?? this.score,
        metadata: metadata ?? this.metadata,
      );

  factory HomeFeedProfileInfo.fromRawJson(String str) =>
      HomeFeedProfileInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory HomeFeedProfileInfo.fromJson(Map<String, dynamic> json) =>
      HomeFeedProfileInfo(
        score: json["score"]?.toDouble(),
        metadata: json["metadata"] == null
            ? null
            : Metadata.fromJson(json["metadata"]),
      );

  Map<String, dynamic> toJson() => {
        "score": score,
        "metadata": metadata?.toJson(),
      };
}

class Metadata {
  final String? address;
  final int? age;
  final String? audio;
  final String? city;
  final List<String>? communicationStyle;
  final String? country;
  final List<String>? dealBreakers;
  final String? drinking;
  final String? education;
  final String? email;
  final String? ethnicity;
  final String? fitnessLevel;
  final String? gender;
  final String? goals;
  final dynamic height;
  final String? hideGoals;
  final String? images;
  final List<String>? importantValues;
  final List<String>? interests;
  final String? isUserVerified;
  final String? name;
  final String? occupation;
  final String? onlyVerifiedHomeFeedProfileInfo;
  final String? pauseProfile;
  final String? phone;
  final String? politicalViews;
  final String? prompts;
  final String? relationshipIntention;
  final String? religion;
  final String? smoking;
  final String? userId;

  Metadata({
    this.address,
    this.age,
    this.audio,
    this.city,
    this.communicationStyle,
    this.country,
    this.dealBreakers,
    this.drinking,
    this.education,
    this.email,
    this.ethnicity,
    this.fitnessLevel,
    this.gender,
    this.goals,
    this.height,
    this.hideGoals,
    this.images,
    this.importantValues,
    this.interests,
    this.isUserVerified,
    this.name,
    this.occupation,
    this.onlyVerifiedHomeFeedProfileInfo,
    this.pauseProfile,
    this.phone,
    this.politicalViews,
    this.prompts,
    this.relationshipIntention,
    this.religion,
    this.smoking,
    this.userId,
  });

  Metadata copyWith({
    String? address,
    int? age,
    String? audio,
    String? city,
    List<String>? communicationStyle,
    String? country,
    List<String>? dealBreakers,
    String? drinking,
    String? education,
    String? email,
    String? ethnicity,
    String? fitnessLevel,
    String? gender,
    String? goals,
    dynamic height,
    String? hideGoals,
    String? images,
    List<String>? importantValues,
    List<String>? interests,
    String? isUserVerified,
    String? name,
    String? occupation,
    String? onlyVerifiedHomeFeedProfileInfo,
    String? pauseProfile,
    String? phone,
    String? politicalViews,
    String? prompts,
    String? relationshipIntention,
    String? religion,
    String? smoking,
    String? userId,
  }) =>
      Metadata(
        address: address ?? this.address,
        age: age ?? this.age,
        audio: audio ?? this.audio,
        city: city ?? this.city,
        communicationStyle: communicationStyle ?? this.communicationStyle,
        country: country ?? this.country,
        dealBreakers: dealBreakers ?? this.dealBreakers,
        drinking: drinking ?? this.drinking,
        education: education ?? this.education,
        email: email ?? this.email,
        ethnicity: ethnicity ?? this.ethnicity,
        fitnessLevel: fitnessLevel ?? this.fitnessLevel,
        gender: gender ?? this.gender,
        goals: goals ?? this.goals,
        height: height ?? this.height,
        hideGoals: hideGoals ?? this.hideGoals,
        images: images ?? this.images,
        importantValues: importantValues ?? this.importantValues,
        interests: interests ?? this.interests,
        isUserVerified: isUserVerified ?? this.isUserVerified,
        name: name ?? this.name,
        occupation: occupation ?? this.occupation,
        onlyVerifiedHomeFeedProfileInfo: onlyVerifiedHomeFeedProfileInfo ??
            this.onlyVerifiedHomeFeedProfileInfo,
        pauseProfile: pauseProfile ?? this.pauseProfile,
        phone: phone ?? this.phone,
        politicalViews: politicalViews ?? this.politicalViews,
        prompts: prompts ?? this.prompts,
        relationshipIntention:
            relationshipIntention ?? this.relationshipIntention,
        religion: religion ?? this.religion,
        smoking: smoking ?? this.smoking,
        userId: userId ?? this.userId,
      );

  factory Metadata.fromRawJson(String str) =>
      Metadata.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Metadata.fromJson(Map<String, dynamic> json) => Metadata(
        address: json["address"],
        age: json["age"],
        audio: json["audio"],
        city: json["city"],
        communicationStyle: json["communicationStyle"] == null
            ? []
            : List<String>.from(json["communicationStyle"]!.map((x) => x)),
        country: json["country"],
        dealBreakers: json["dealBreakers"] == null
            ? []
            : List<String>.from(json["dealBreakers"]!.map((x) => x)),
        drinking: json["drinking"],
        education: json["education"],
        email: json["email"],
        ethnicity: json["ethnicity"],
        fitnessLevel: json["fitnessLevel"],
        gender: json["gender"],
        goals: json["goals"],
        height: json["height"],
        hideGoals: json["hideGoals"],
        images: json["images"],
        importantValues: json["importantValues"] == null
            ? []
            : List<String>.from(json["importantValues"]!.map((x) => x)),
        interests: json["interests"] == null
            ? []
            : List<String>.from(json["interests"]!.map((x) => x)),
        isUserVerified: json["isUserVerified"],
        name: json["name"],
        occupation: json["occupation"],
        onlyVerifiedHomeFeedProfileInfo:
            json["onlyVerifiedHomeFeedProfileInfo"],
        pauseProfile: json["pauseProfile"],
        phone: json["phone"],
        politicalViews: json["politicalViews"],
        prompts: json["prompts"],
        relationshipIntention: json["relationshipIntention"],
        religion: json["religion"],
        smoking: json["smoking"],
        userId: json["userId"],
      );

  Map<String, dynamic> toJson() => {
        "address": address,
        "age": age,
        "audio": audio,
        "city": city,
        "communicationStyle": communicationStyle == null
            ? []
            : List<dynamic>.from(communicationStyle!.map((x) => x)),
        "country": country,
        "dealBreakers": dealBreakers == null
            ? []
            : List<dynamic>.from(dealBreakers!.map((x) => x)),
        "drinking": drinking,
        "education": education,
        "email": email,
        "ethnicity": ethnicity,
        "fitnessLevel": fitnessLevel,
        "gender": gender,
        "goals": goals,
        "height": height,
        "hideGoals": hideGoals,
        "images": images,
        "importantValues": importantValues == null
            ? []
            : List<dynamic>.from(importantValues!.map((x) => x)),
        "interests": interests == null
            ? []
            : List<dynamic>.from(interests!.map((x) => x)),
        "isUserVerified": isUserVerified,
        "name": name,
        "occupation": occupation,
        "onlyVerifiedHomeFeedProfileInfo": onlyVerifiedHomeFeedProfileInfo,
        "pauseProfile": pauseProfile,
        "phone": phone,
        "politicalViews": politicalViews,
        "prompts": prompts,
        "relationshipIntention": relationshipIntention,
        "religion": religion,
        "smoking": smoking,
        "userId": userId,
      };
}
