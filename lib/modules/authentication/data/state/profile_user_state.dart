import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:swipe/modules/profile/views/components/account_main_header.dart';

class UserProfileState {
  final String? name;
  final String? height;
  final String? educationLevel;
  final String? gender;
  final String? ethnicityShort;
  final String? expectation;
  final String? relationshipType;
  AccountTab? activeAccountTab;

  final String? religion;
  final String? alcohol; // maps from API 'drinking'
  final String? likeMeets;
  final String? relationship;
  final String? relationshipStatus; // maps from API 'relationshipIntention'
  final int? minPreferredAge;
  final int? maxPreferredAge;
  int? preferredDistance;
  final String? smoke; // maps from API 'smoking'
  final String? activityLevel; // maps from API 'fitnessLevel'
  final String? bio;
  final String? politicalView; // maps from API 'politicalViews'
  final DateTime? dob;
  final bool? showGender, showOnProfile;

  final List<String>? loveLanguages;
  final List<String>? communication;
  final List<String>? communicationStyle; // API field
  final List<String>? interests; // API field
  final List<String>? importantValues; // API field
  final List<String>? dealBreakers; // API field
  final String? ethnicity;
  final List<String>? religionPreference;
  final List<String>? genderPreference;
  final List<String>? relationshipTypePreference;
  final Map<String, XFile>? images;
  final Set<String>? uploadingLabels;

  // NEW: surfaced from API ("profileCompletion": "88")
  final String? profileCompletion;

  UserProfileState({
    this.name,
    this.height,
    this.relationship,
    this.uploadingLabels,
    this.genderPreference,
    this.religionPreference,
    this.activityLevel,
    this.politicalView,
    this.bio,
    this.relationshipStatus,
    this.minPreferredAge,
    this.maxPreferredAge,
    this.preferredDistance,
    this.interests,
    this.importantValues,
    this.dealBreakers,
    this.ethnicity,
    this.educationLevel,
    this.dob,
    this.gender,
    this.ethnicityShort,
    this.showGender,
    this.showOnProfile,
    this.relationshipType,
    this.relationshipTypePreference,
    AccountTab? activeAccountTab,
    this.expectation,
    this.religion,
    this.loveLanguages,
    this.images,
    this.likeMeets,
    this.communication,
    this.communicationStyle,
    this.smoke,
    this.alcohol,
    this.profileCompletion,
  }) : activeAccountTab = activeAccountTab ?? AccountTab.myAccount;

  UserProfileState copyWith({
    String? name,
    String? height,
    String? educationLevel,
    String? gender,
    String? expectation,
    String? religion,
    String? ethnicityShort,
    String? alcohol,
    String? relationship,
    String? smoke,
    String? bio,
    String? politicalView,
    String? activityLevel,
    AccountTab? activeAccountTab,
    String? relationshipStatus,
    String? relationshipType,
    DateTime? dob,
    bool? showGender,
    bool? showOnProfile,
    String? likeMeets,
    List<String>? loveLanguages,
    List<String>? communication,
    List<String>? communicationStyle,
    List<String>? interests,
    List<String>? importantValues,
    List<String>? dealBreakers,
    String? ethnicity,
    List<String>? genderPreference,
    List<String>? religionPreference,
    List<String>? relationshipTypePreference,
    int? minPreferredAge,
    int? maxPreferredAge,
    int? preferredDistance,
    Map<String, XFile>? images,
    Set<String>? uploadingLabels,
    String? profileCompletion,
  }) {
    return UserProfileState(
      name: name ?? this.name,
      bio: bio ?? this.bio,
      height: height ?? this.height,
      gender: gender ?? this.gender,
      religionPreference: religionPreference ?? this.religionPreference,
      religion: religion ?? this.religion,
      smoke: smoke ?? this.smoke,
      activityLevel: activityLevel ?? this.activityLevel,
      relationshipStatus: relationshipStatus ?? this.relationshipStatus,
      minPreferredAge: minPreferredAge ?? this.minPreferredAge,
      maxPreferredAge: maxPreferredAge ?? this.maxPreferredAge,
      preferredDistance: preferredDistance ?? this.preferredDistance,
      interests: interests ?? this.interests,
      importantValues: importantValues ?? this.importantValues,
      dealBreakers: dealBreakers ?? this.dealBreakers,
      relationship: relationship ?? this.relationship,
      likeMeets: likeMeets ?? this.likeMeets,
      politicalView: politicalView ?? this.politicalView,
      loveLanguages: loveLanguages ?? this.loveLanguages,
      genderPreference: genderPreference ?? this.genderPreference,
      ethnicity: ethnicity ?? this.ethnicity,
      communication: communication ?? this.communication,
      communicationStyle: communicationStyle ?? this.communicationStyle,
      educationLevel: educationLevel ?? this.educationLevel,
      dob: dob ?? this.dob,
      showGender: showGender ?? this.showGender,
      showOnProfile: showOnProfile ?? this.showOnProfile,
      expectation: expectation ?? this.expectation,
      images: images ?? this.images,
      alcohol: alcohol ?? this.alcohol,
      relationshipTypePreference:
          relationshipTypePreference ?? this.relationshipTypePreference,
      relationshipType: relationshipType ?? this.relationshipType,
      uploadingLabels: uploadingLabels ?? this.uploadingLabels,
      activeAccountTab:
          activeAccountTab ?? this.activeAccountTab ?? AccountTab.myAccount,
      ethnicityShort: ethnicityShort ?? this.ethnicityShort,
      profileCompletion: profileCompletion ?? this.profileCompletion,
    );
  }

  /// Build from a single API object inside "data": [ { ... } ]
  factory UserProfileState.fromApiObject(Map<String, dynamic> json) {
    List<String> list(dynamic v) => v == null
        ? <String>[]
        : List<String>.from((v as List).map((x) => x.toString()));

    return UserProfileState(
      // name/username (if you want username, map here)
      name: json['username']?.toString(),

      religion: json['religion']?.toString(),
      alcohol: json['drinking']?.toString(), // "No"
      smoke: json['smoking']?.toString(), // "Yes" / "No" etc.
      communicationStyle: list(json['communicationStyle']),
      relationshipStatus: json['relationshipIntention']?.toString(),
      interests: list(json['interests']),
      activityLevel: json['fitnessLevel']?.toString(), // "Very active"
      dealBreakers: list(json['dealBreakers']),
      politicalView: json['politicalViews']?.toString(), // "Conservative"
      importantValues: list(json['importantValues']),
      profileCompletion: json['profileCompletion']?.toString(),
    );
  }

  /// Build from the full API response { statusCode, success, data: [ ... ] }
  factory UserProfileState.fromApiResponse(Map<String, dynamic> response) {
    final data = response['data'];
    if (data is List && data.isNotEmpty && data.first is Map<String, dynamic>) {
      return UserProfileState.fromApiObject(data.first as Map<String, dynamic>);
    }
    // Fallback to empty state if structure unexpected
    return UserProfileState();
  }
}
