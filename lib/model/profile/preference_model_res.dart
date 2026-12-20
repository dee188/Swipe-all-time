import 'dart:convert';

class PreferenceModel {
  final int? statusCode;
  final bool? success;
  final List<PreferenceData>? data;

  PreferenceModel({
    this.statusCode,
    this.success,
    this.data,
  });

  PreferenceModel copyWith({
    int? statusCode,
    bool? success,
    List<PreferenceData>? data,
  }) =>
      PreferenceModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory PreferenceModel.fromRawJson(String str) =>
      PreferenceModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PreferenceModel.fromJson(Map<String, dynamic> json) =>
      PreferenceModel(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<PreferenceData>.from(
                json["data"]!.map((x) => PreferenceData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class PreferenceData {
  final String? id;
  final String? genderPreference;
  final List<String>? religionPreference;
  final List<int>? ageRangePreference;
  final List<String>? communicationStylePreference;
  final List<String>? relationshipIntentPreference;
  final String? drinkingPreference;
  final String? smokingPreference;
  final List<String>? interestPreference;
  final List<String>? ethnicityPreference;
  final int? maxDistancePreference;
  final List<String>? fitnessLevelPreference;
  final List<double>? heightRangePreference;
  final String? politicalViewsPreference;
  final List<String>? dealBreakersPreference;
  final List<String>? importantValuesPreference;

  PreferenceData({
    this.id,
    this.genderPreference,
    this.religionPreference,
    this.ageRangePreference,
    this.communicationStylePreference,
    this.relationshipIntentPreference,
    this.drinkingPreference,
    this.smokingPreference,
    this.interestPreference,
    this.ethnicityPreference,
    this.maxDistancePreference,
    this.fitnessLevelPreference,
    this.heightRangePreference,
    this.politicalViewsPreference,
    this.dealBreakersPreference,
    this.importantValuesPreference,
  });

  PreferenceData copyWith({
    String? id,
    String? genderPreference,
    List<String>? religionPreference,
    List<int>? ageRangePreference,
    List<String>? communicationStylePreference,
    List<String>? relationshipIntentPreference,
    String? drinkingPreference,
    String? smokingPreference,
    List<String>? interestPreference,
    List<String>? ethnicityPreference,
    int? maxDistancePreference,
    List<String>? fitnessLevelPreference,
    List<double>? heightRangePreference,
    String? politicalViewsPreference,
    List<String>? dealBreakersPreference,
    List<String>? importantValuesPreference,
  }) =>
      PreferenceData(
        id: id ?? this.id,
        genderPreference: genderPreference ?? this.genderPreference,
        religionPreference: religionPreference ?? this.religionPreference,
        ageRangePreference: ageRangePreference ?? this.ageRangePreference,
        communicationStylePreference:
            communicationStylePreference ?? this.communicationStylePreference,
        relationshipIntentPreference:
            relationshipIntentPreference ?? this.relationshipIntentPreference,
        drinkingPreference: drinkingPreference ?? this.drinkingPreference,
        smokingPreference: smokingPreference ?? this.smokingPreference,
        interestPreference: interestPreference ?? this.interestPreference,
        ethnicityPreference: ethnicityPreference ?? this.ethnicityPreference,
        maxDistancePreference:
            maxDistancePreference ?? this.maxDistancePreference,
        fitnessLevelPreference:
            fitnessLevelPreference ?? this.fitnessLevelPreference,
        heightRangePreference:
            heightRangePreference ?? this.heightRangePreference,
        politicalViewsPreference:
            politicalViewsPreference ?? this.politicalViewsPreference,
        dealBreakersPreference:
            dealBreakersPreference ?? this.dealBreakersPreference,
        importantValuesPreference:
            importantValuesPreference ?? this.importantValuesPreference,
      );

  factory PreferenceData.fromRawJson(String str) =>
      PreferenceData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PreferenceData.fromJson(Map<String, dynamic> json) => PreferenceData(
        id: json["\u0024id"],
        genderPreference: json["genderPreference"],
        religionPreference: json["religionPreference"] == null
            ? []
            : List<String>.from(json["religionPreference"]!.map((x) => x)),
        ageRangePreference: json["ageRangePreference"] == null
            ? []
            : List<int>.from(json["ageRangePreference"]!.map((x) => x)),
        communicationStylePreference:
            json["communicationStylePreference"] == null
                ? []
                : List<String>.from(
                    json["communicationStylePreference"]!.map((x) => x)),
        relationshipIntentPreference:
            json["relationshipIntentPreference"] == null
                ? []
                : List<String>.from(
                    json["relationshipIntentPreference"]!.map((x) => x)),
        drinkingPreference: json["drinkingPreference"],
        smokingPreference: json["smokingPreference"],
        interestPreference: json["interestPreference"] == null
            ? []
            : List<String>.from(json["interestPreference"]!.map((x) => x)),
        ethnicityPreference: json["ethnicityPreference"] == null
            ? []
            : List<String>.from(json["ethnicityPreference"]!.map((x) => x)),
        maxDistancePreference: json["maxDistancePreference"],
        fitnessLevelPreference: json["fitnessLevelPreference"] == null
            ? []
            : List<String>.from(json["fitnessLevelPreference"]!.map((x) => x)),
        heightRangePreference: json["heightRangePreference"] == null
            ? []
            : List<double>.from(
                json["heightRangePreference"]!.map((x) => x?.toDouble())),
        politicalViewsPreference: json["politicalViewsPreference"],
        dealBreakersPreference: json["dealBreakersPreference"] == null
            ? []
            : List<String>.from(json["dealBreakersPreference"]!.map((x) => x)),
        importantValuesPreference: json["importantValuesPreference"] == null
            ? []
            : List<String>.from(
                json["importantValuesPreference"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "genderPreference": genderPreference,
        "religionPreference": religionPreference == null
            ? []
            : List<dynamic>.from(religionPreference!.map((x) => x)),
        "ageRangePreference": ageRangePreference == null
            ? []
            : List<dynamic>.from(ageRangePreference!.map((x) => x)),
        "communicationStylePreference": communicationStylePreference == null
            ? []
            : List<dynamic>.from(communicationStylePreference!.map((x) => x)),
        "relationshipIntentPreference": relationshipIntentPreference == null
            ? []
            : List<dynamic>.from(relationshipIntentPreference!.map((x) => x)),
        "drinkingPreference": drinkingPreference,
        "smokingPreference": smokingPreference,
        "interestPreference": interestPreference == null
            ? []
            : List<dynamic>.from(interestPreference!.map((x) => x)),
        "ethnicityPreference": ethnicityPreference == null
            ? []
            : List<dynamic>.from(ethnicityPreference!.map((x) => x)),
        "maxDistancePreference": maxDistancePreference,
        "fitnessLevelPreference": fitnessLevelPreference == null
            ? []
            : List<dynamic>.from(fitnessLevelPreference!.map((x) => x)),
        "heightRangePreference": heightRangePreference == null
            ? []
            : List<dynamic>.from(heightRangePreference!.map((x) => x)),
        "politicalViewsPreference": politicalViewsPreference,
        "dealBreakersPreference": dealBreakersPreference == null
            ? []
            : List<dynamic>.from(dealBreakersPreference!.map((x) => x)),
        "importantValuesPreference": importantValuesPreference == null
            ? []
            : List<dynamic>.from(importantValuesPreference!.map((x) => x)),
      };
}
