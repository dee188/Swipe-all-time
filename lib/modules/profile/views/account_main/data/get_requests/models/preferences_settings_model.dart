import 'dart:convert';

PreferenceSettingsModel preferenceSettingsModelFromJson(String str) =>
    PreferenceSettingsModel.fromJson(json.decode(str));

String preferenceSettingsModelToJson(PreferenceSettingsModel data) =>
    json.encode(data.toJson());

class PreferenceSettingsModel {
  PreferenceSettingsInfo? data;

  PreferenceSettingsModel({this.data});

  PreferenceSettingsModel copyWith({PreferenceSettingsInfo? data}) =>
      PreferenceSettingsModel(data: data ?? this.data);

  factory PreferenceSettingsModel.fromJson(Map<String, dynamic> json) =>
      PreferenceSettingsModel(
        data: json["data"] == null
            ? null
            : PreferenceSettingsInfo.fromJson(
                // your API sends { "data": [ {..} ] } not a single object
                json["data"] is List && json["data"].isNotEmpty
                    ? json["data"][0]
                    : json["data"],
              ),
      );

  Map<String, dynamic> toJson() => {
        "data": data?.toJson(),
      };
}

class PreferenceSettingsInfo {
  final String? id;
  final Email? email;
  final PhoneNumber? phoneNumber;
  final String? verification;
  final List<int>? ageRange;
  final String? religion;
  final String? drinking;
  final String? ethnicityShort;
  final int? distance;
  final List<double>? heightRange;
  final String? relationshipGoal;
  final List<String>? hobbies;
  final List<String>? genderPreference;
  final List<String>? communicationStyle;
  final String? smoking;
  final bool? isLoading;
  final List<String>? interests;
  final bool? hideGoals;
  final bool? hideSocials;
  final bool? pauseProfile;
  final bool? onlyVerifiedMatch;
  final List<String>? religionPreference;
  final List<String>? loveLanguages;
  final List<String>? ethnicityPreference;
  final List<String>? relationshipTypePreference;
  final String? relationshipType;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic percentageCompletion;
  final String? activityLevel;
  final String? politicalViews;
  final List<String>? importantValues;
  final List<String>? dealBreakers;

  PreferenceSettingsInfo({
    this.id,
    this.email,
    this.phoneNumber,
    this.verification,
    this.ageRange,
    this.religion,
    this.drinking,
    this.ethnicityShort,
    this.distance,
    this.heightRange,
    this.relationshipGoal,
    this.hobbies,
    this.genderPreference,
    this.communicationStyle,
    this.smoking,
    this.isLoading,
    this.interests,
    this.hideGoals,
    this.hideSocials,
    this.pauseProfile,
    this.onlyVerifiedMatch,
    this.religionPreference,
    this.loveLanguages,
    this.ethnicityPreference,
    this.relationshipTypePreference,
    this.relationshipType,
    this.createdAt,
    this.updatedAt,
    this.percentageCompletion,
    this.activityLevel,
    this.politicalViews,
    this.importantValues,
    this.dealBreakers,
  });

  PreferenceSettingsInfo copyWith({
    String? id,
    Email? email,
    PhoneNumber? phoneNumber,
    String? verification,
    List<int>? ageRange,
    String? religion,
    String? drinking,
    String? ethnicityShort,
    int? distance,
    List<double>? heightRange,
    String? relationshipGoal,
    List<String>? hobbies,
    List<String>? genderPreference,
    List<String>? communicationStyle,
    String? smoking,
    bool? isLoading,
    List<String>? interests,
    bool? hideGoals,
    bool? hideSocials,
    bool? pauseProfile,
    bool? onlyVerifiedMatch,
    List<String>? religionPreference,
    List<String>? loveLanguages,
    List<String>? ethnicityPreference,
    List<String>? relationshipTypePreference,
    String? relationshipType,
    DateTime? createdAt,
    DateTime? updatedAt,
    dynamic percentageCompletion,
    String? activityLevel,
    String? politicalViews,
    List<String>? importantValues,
    List<String>? dealBreakers,
  }) =>
      PreferenceSettingsInfo(
        id: id ?? this.id,
        email: email ?? this.email,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        verification: verification ?? this.verification,
        ageRange: ageRange ?? this.ageRange,
        religion: religion ?? this.religion,
        drinking: drinking ?? this.drinking,
        ethnicityShort: ethnicityShort ?? this.ethnicityShort,
        distance: distance ?? this.distance,
        heightRange: heightRange ?? this.heightRange,
        relationshipGoal: relationshipGoal ?? this.relationshipGoal,
        hobbies: hobbies ?? this.hobbies,
        genderPreference: genderPreference ?? this.genderPreference,
        communicationStyle: communicationStyle ?? this.communicationStyle,
        smoking: smoking ?? this.smoking,
        isLoading: isLoading ?? this.isLoading,
        interests: interests ?? this.interests,
        hideGoals: hideGoals ?? this.hideGoals,
        hideSocials: hideSocials ?? this.hideSocials,
        pauseProfile: pauseProfile ?? this.pauseProfile,
        onlyVerifiedMatch: onlyVerifiedMatch ?? this.onlyVerifiedMatch,
        religionPreference: religionPreference ?? this.religionPreference,
        loveLanguages: loveLanguages ?? this.loveLanguages,
        ethnicityPreference: ethnicityPreference ?? this.ethnicityPreference,
        relationshipTypePreference:
            relationshipTypePreference ?? this.relationshipTypePreference,
        relationshipType: relationshipType ?? this.relationshipType,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        percentageCompletion: percentageCompletion ?? this.percentageCompletion,
        activityLevel: activityLevel ?? this.activityLevel,
        politicalViews: politicalViews ?? this.politicalViews,
        importantValues: importantValues ?? this.importantValues,
        dealBreakers: dealBreakers ?? this.dealBreakers,
      );

  factory PreferenceSettingsInfo.fromJson(Map<String, dynamic> json) =>
      PreferenceSettingsInfo(
        id: json["\u0024id"],
        email: json["email"] == null ? null : Email.fromJson(json["email"]),
        phoneNumber: json["phone_number"] == null
            ? null
            : PhoneNumber.fromJson(json["phone_number"]),
        verification: json["verification"],
        ageRange: json["age_range"] == null
            ? []
            : List<int>.from(json["age_range"].map((x) => x)),
        religion: json["religion"],
        drinking: json["drinking"],
        ethnicityShort: json["ethnicity_short"],
        distance: json["distance"],
        heightRange: json["height_range"] == null
            ? []
            : List<double>.from(json["height_range"].map((x) => x.toDouble())),
        relationshipGoal: json["relationship_goal"],
        hobbies: json["hobbies"] == null
            ? []
            : List<String>.from(json["hobbies"].map((x) => x)),
        genderPreference: json["gender_preference"] == null
            ? []
            : List<String>.from(json["gender_preference"].map((x) => x)),
        communicationStyle: json["communication_style"] == null
            ? []
            : List<String>.from(json["communication_style"].map((x) => x)),
        smoking: json["smoking"],
        interests: json["interests"] == null
            ? []
            : List<String>.from(json["interests"].map((x) => x)),
        hideGoals: json["hide_goals"],
        hideSocials: json["hide_socials"],
        pauseProfile: json["pause_profile"],
        onlyVerifiedMatch: json["only_verified_match"],
        religionPreference: json["religion_preference"] == null
            ? []
            : List<String>.from(json["religion_preference"].map((x) => x)),
        loveLanguages: json["love_languages"] == null
            ? []
            : List<String>.from(json["love_languages"].map((x) => x)),
        ethnicityPreference: json["ethnicity_preference"] == null
            ? []
            : List<String>.from(json["ethnicity_preference"].map((x) => x)),
        relationshipTypePreference: json["relationship_type_preference"] == null
            ? []
            : List<String>.from(
                json["relationship_type_preference"].map((x) => x)),
        relationshipType: json["relationship_type"],
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
        percentageCompletion: json["percentage_completion"],
        activityLevel: json["activity_level"],
        politicalViews: json["political_views"],
        importantValues: json["important_values"] == null
            ? []
            : List<String>.from(json["important_values"].map((x) => x)),
        dealBreakers: json["deal_breakers"] == null
            ? []
            : List<String>.from(json["deal_breakers"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "email": email?.toJson(),
        "phone_number": phoneNumber?.toJson(),
        "verification": verification,
        "age_range": ageRange ?? [],
        "religion": religion,
        "drinking": drinking,
        "ethnicity_short": ethnicityShort,
        "distance": distance,
        "height_range": heightRange ?? [],
        "relationship_goal": relationshipGoal,
        "hobbies": hobbies ?? [],
        "gender_preference": genderPreference ?? [],
        "communication_style": communicationStyle ?? [],
        "smoking": smoking,
        "interests": interests ?? [],
        "hide_goals": hideGoals,
        "hide_socials": hideSocials,
        "pause_profile": pauseProfile,
        "only_verified_match": onlyVerifiedMatch,
        "religion_preference": religionPreference ?? [],
        "love_languages": loveLanguages ?? [],
        "ethnicity_preference": ethnicityPreference ?? [],
        "relationship_type_preference": relationshipTypePreference ?? [],
        "relationship_type": relationshipType,
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
        "percentage_completion": percentageCompletion,
        "activity_level": activityLevel,
        "political_views": politicalViews,
        "important_values": importantValues ?? [],
        "deal_breakers": dealBreakers ?? [],
      };
}

class Email {
  final String? email;
  final String? status;

  Email({this.email, this.status});

  factory Email.fromJson(Map<String, dynamic> json) =>
      Email(email: json["email"], status: json["status"]);

  Map<String, dynamic> toJson() => {"email": email, "status": status};
}

class PhoneNumber {
  final String? phoneNumber;
  final String? status;

  PhoneNumber({this.phoneNumber, this.status});

  factory PhoneNumber.fromJson(Map<String, dynamic> json) => PhoneNumber(
        phoneNumber: json["phone_number"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "phone_number": phoneNumber,
        "status": status,
      };
}
