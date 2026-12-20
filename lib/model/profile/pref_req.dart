class UserPreferenceRequestModel {
  final String? userId;

  // Full preference set
  final String? genderPreference; // "Men", "Women", "Non-binary", "Open to all"
  final List<String>? religionPreference;
  final List<int>? ageRangePreference; // [min, max]
  final List<String>? communicationStylePreference;
  final List<String>? relationshipIntentPreference;
  final String? drinkingPreference; // "Yes", "Occasionally", "No"
  final String? smokingPreference; // "Yes", "Occasionally", "No"
  final List<String>? interestPreference;
  final List<String>? ethnicityPreference;
  final int? maxDistancePreference;
  final List<String>? fitnessLevelPreference;
  final List<String>? heightRangePreference; // keep as strings like "5’9”"
  final String? politicalViewsPreference;
  final List<String>? importantValuesPreference;
  final List<String>? dealBreakersPreference;

  const UserPreferenceRequestModel({
    this.userId,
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
    this.importantValuesPreference,
    this.dealBreakersPreference,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> json = {};
    if (userId != null) json['userId'] = userId;
    if (genderPreference != null) json['genderPreference'] = genderPreference;
    if (religionPreference != null) {
      json['religionPreference'] = religionPreference;
    }
    if (ageRangePreference != null) {
      json['ageRangePreference'] = ageRangePreference;
    }
    if (communicationStylePreference != null) {
      json['communicationStylePreference'] = communicationStylePreference;
    }
    // if (relationshipIntentPreference != null) {
    //   json['relationshipIntentPreference'] = relationshipIntentPreference;
    // }
    if (relationshipIntentPreference != null &&
        relationshipIntentPreference!.isNotEmpty) {
      json['relationshipIntentPreference'] = relationshipIntentPreference;
    }
    // if (relationshipIntentPreference != null &&
    //     relationshipIntentPreference!.isNotEmpty) {
    //   json['relationshipIntentPreference'] = relationshipIntentPreference!
    //       .join(","); // or pick first with `.first`
    // }
    if (drinkingPreference != null) {
      json['drinkingPreference'] = drinkingPreference;
    }
    if (smokingPreference != null) {
      json['smokingPreference'] = smokingPreference;
    }
    if (interestPreference != null) {
      json['interestPreference'] = interestPreference;
    }
    if (ethnicityPreference != null) {
      json['ethnicityPreference'] = ethnicityPreference;
    }
    if (maxDistancePreference != null) {
      json['maxDistancePreference'] = maxDistancePreference;
    }
    if (fitnessLevelPreference != null) {
      json['fitnessLevelPreference'] = fitnessLevelPreference;
    }
    if (heightRangePreference != null) {
      json['heightRangePreference'] = heightRangePreference;
    }
    if (politicalViewsPreference != null) {
      json['politicalViewsPreference'] = politicalViewsPreference;
    }
    if (importantValuesPreference != null) {
      json['importantValuesPreference'] = importantValuesPreference;
    }
    if (dealBreakersPreference != null) {
      json['dealBreakersPreference'] = dealBreakersPreference;
    }
    return json;
  }

  factory UserPreferenceRequestModel.fromJson(Map<String, dynamic> json) {
    List<String>? asListFromStringOrList(dynamic v) {
      if (v == null) return null;
      if (v is List) return v.cast<String>();
      if (v is String) {
        final s = v.trim();
        if (s.isEmpty) return [];
        return s
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
      return null;
    }

    return UserPreferenceRequestModel(
      userId: json['userId'],
      genderPreference: json['genderPreference'],
      religionPreference: (json['religionPreference'] as List?)?.cast<String>(),
      ageRangePreference: (json['ageRangePreference'] as List?)?.cast<int>(),
      communicationStylePreference:
          (json['communicationStylePreference'] as List?)?.cast<String>(),
      // relationshipIntentPreference:
      //     (json['relationshipIntentPreference'] as List?)?.cast<String>(),
      relationshipIntentPreference:
          asListFromStringOrList(json['relationshipIntentPreference']),

      drinkingPreference: json['drinkingPreference'],
      smokingPreference: json['smokingPreference'],
      interestPreference: (json['interestPreference'] as List?)?.cast<String>(),
      ethnicityPreference:
          (json['ethnicityPreference'] as List?)?.cast<String>(),
      maxDistancePreference: json['maxDistancePreference'],
      fitnessLevelPreference:
          (json['fitnessLevelPreference'] as List?)?.cast<String>(),
      heightRangePreference:
          (json['heightRangePreference'] as List?)?.cast<String>(),
      politicalViewsPreference: json['politicalViewsPreference'],
      importantValuesPreference:
          (json['importantValuesPreference'] as List?)?.cast<String>(),
      dealBreakersPreference:
          (json['dealBreakersPreference'] as List?)?.cast<String>(),
    );
  }

  UserPreferenceRequestModel copyWith({
    String? userId,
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
    List<String>? heightRangePreference,
    String? politicalViewsPreference,
    List<String>? importantValuesPreference,
    List<String>? dealBreakersPreference,
  }) {
    return UserPreferenceRequestModel(
      userId: userId ?? this.userId,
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
      importantValuesPreference:
          importantValuesPreference ?? this.importantValuesPreference,
      dealBreakersPreference:
          dealBreakersPreference ?? this.dealBreakersPreference,
    );
  }
}
