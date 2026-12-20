import 'dart:convert';

class TherapistGetRes {
  final int? statusCode;
  final bool? success;
  final List<TherapistData>? data;

  TherapistGetRes({
    this.statusCode,
    this.success,
    this.data,
  });

  TherapistGetRes copyWith({
    int? statusCode,
    bool? success,
    List<TherapistData>? data,
  }) =>
      TherapistGetRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory TherapistGetRes.fromRawJson(String str) =>
      TherapistGetRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistGetRes.fromJson(Map<String, dynamic> json) =>
      TherapistGetRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<TherapistData>.from(
                json["data"].map((x) => TherapistData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class TherapistData {
  final String? id;
  final bool? isPublic;
  final String? fullName;
  final String? professionalTitle;
  final DateTime? dateOfBirth;
  final String? residentialAddress;
  final String? countryOfPractice;
  final String? stateOfPractice;
  final String? cityOfPractice;
  final int? yearsOfExperience;
  final List<String>? specializations;
  final List<String>? languagesSpoken;
  final String? consultationType;
  final int? rateCentsPerHour;
  final String? highestQualification;
  final String? licenseCertNumber;
  final String? issuingBody;
  final List<dynamic>? licenseFiles;
  final List<dynamic>? identityFiles;
  final String? therapeuticApproach;
  final String? clientPromptExamples;
  final bool? acceptsEmergencyOrCrisis;
  final bool? acknowledgedProfessionalConduct;
  final String? applicationStatus;
  final String? bio;
  final String? avatarFileId;

  TherapistData({
    this.id,
    this.isPublic,
    this.fullName,
    this.professionalTitle,
    this.dateOfBirth,
    this.residentialAddress,
    this.countryOfPractice,
    this.stateOfPractice,
    this.cityOfPractice,
    this.yearsOfExperience,
    this.specializations,
    this.languagesSpoken,
    this.consultationType,
    this.rateCentsPerHour,
    this.highestQualification,
    this.licenseCertNumber,
    this.issuingBody,
    this.licenseFiles,
    this.identityFiles,
    this.therapeuticApproach,
    this.clientPromptExamples,
    this.acceptsEmergencyOrCrisis,
    this.acknowledgedProfessionalConduct,
    this.applicationStatus,
    this.bio,
    this.avatarFileId,
  });

  TherapistData copyWith({
    String? id,
    bool? isPublic,
    String? fullName,
    String? professionalTitle,
    DateTime? dateOfBirth,
    String? residentialAddress,
    String? countryOfPractice,
    String? stateOfPractice,
    String? cityOfPractice,
    int? yearsOfExperience,
    List<String>? specializations,
    List<String>? languagesSpoken,
    String? consultationType,
    int? rateCentsPerHour,
    String? highestQualification,
    String? licenseCertNumber,
    String? issuingBody,
    List<dynamic>? licenseFiles,
    List<dynamic>? identityFiles,
    String? therapeuticApproach,
    String? clientPromptExamples,
    bool? acceptsEmergencyOrCrisis,
    bool? acknowledgedProfessionalConduct,
    String? applicationStatus,
    String? bio,
    String? avatarFileId,
  }) =>
      TherapistData(
        id: id ?? this.id,
        isPublic: isPublic ?? this.isPublic,
        fullName: fullName ?? this.fullName,
        professionalTitle: professionalTitle ?? this.professionalTitle,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        residentialAddress: residentialAddress ?? this.residentialAddress,
        countryOfPractice: countryOfPractice ?? this.countryOfPractice,
        stateOfPractice: stateOfPractice ?? this.stateOfPractice,
        cityOfPractice: cityOfPractice ?? this.cityOfPractice,
        yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
        specializations: specializations ?? this.specializations,
        languagesSpoken: languagesSpoken ?? this.languagesSpoken,
        consultationType: consultationType ?? this.consultationType,
        rateCentsPerHour: rateCentsPerHour ?? this.rateCentsPerHour,
        highestQualification: highestQualification ?? this.highestQualification,
        licenseCertNumber: licenseCertNumber ?? this.licenseCertNumber,
        issuingBody: issuingBody ?? this.issuingBody,
        licenseFiles: licenseFiles ?? this.licenseFiles,
        identityFiles: identityFiles ?? this.identityFiles,
        therapeuticApproach: therapeuticApproach ?? this.therapeuticApproach,
        clientPromptExamples: clientPromptExamples ?? this.clientPromptExamples,
        acceptsEmergencyOrCrisis:
            acceptsEmergencyOrCrisis ?? this.acceptsEmergencyOrCrisis,
        acknowledgedProfessionalConduct: acknowledgedProfessionalConduct ??
            this.acknowledgedProfessionalConduct,
        applicationStatus: applicationStatus ?? this.applicationStatus,
        bio: bio ?? this.bio,
        avatarFileId: avatarFileId ?? this.avatarFileId,
      );

  factory TherapistData.fromRawJson(String str) =>
      TherapistData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistData.fromJson(Map<String, dynamic> json) => TherapistData(
        id: json["\$id"],
        isPublic: json["isPublic"],
        fullName: json["fullName"],
        professionalTitle: json["professionalTitle"],
        dateOfBirth: json["dateOfBirth"] == null
            ? null
            : DateTime.tryParse(json["dateOfBirth"]),
        residentialAddress: json["residentialAddress"],
        countryOfPractice: json["countryOfPractice"],
        stateOfPractice: json["stateOfPractice"],
        cityOfPractice: json["cityOfPractice"],
        yearsOfExperience: json["yearsOfExperience"],
        specializations: json["specializations"] == null
            ? []
            : List<String>.from(json["specializations"].map((x) => x)),
        languagesSpoken: json["languagesSpoken"] == null
            ? []
            : List<String>.from(json["languagesSpoken"].map((x) => x)),
        consultationType: json["consultationType"],
        rateCentsPerHour: json["rateCentsPerHour"],
        highestQualification: json["highestQualification"],
        licenseCertNumber: json["licenseCertNumber"],
        issuingBody: json["issuingBody"],
        licenseFiles: json["licenseFiles"] == null
            ? []
            : List<dynamic>.from(json["licenseFiles"].map((x) => x)),
        identityFiles: json["identityFiles"] == null
            ? []
            : List<dynamic>.from(json["identityFiles"].map((x) => x)),
        therapeuticApproach: json["therapeuticApproach"],
        clientPromptExamples: json["clientPromptExamples"],
        acceptsEmergencyOrCrisis: json["acceptsEmergencyOrCrisis"],
        acknowledgedProfessionalConduct:
            json["acknowledgedProfessionalConduct"],
        applicationStatus: json["applicationStatus"],
        bio: json["bio"],
        avatarFileId: json["avatarFileId"],
      );

  Map<String, dynamic> toJson() => {
        "\$id": id,
        "isPublic": isPublic,
        "fullName": fullName,
        "professionalTitle": professionalTitle,
        "dateOfBirth": dateOfBirth == null
            ? null
            : "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "residentialAddress": residentialAddress,
        "countryOfPractice": countryOfPractice,
        "stateOfPractice": stateOfPractice,
        "cityOfPractice": cityOfPractice,
        "yearsOfExperience": yearsOfExperience,
        "specializations": specializations == null
            ? []
            : List<dynamic>.from(specializations!.map((x) => x)),
        "languagesSpoken": languagesSpoken == null
            ? []
            : List<dynamic>.from(languagesSpoken!.map((x) => x)),
        "consultationType": consultationType,
        "rateCentsPerHour": rateCentsPerHour,
        "highestQualification": highestQualification,
        "licenseCertNumber": licenseCertNumber,
        "issuingBody": issuingBody,
        "licenseFiles": licenseFiles == null
            ? []
            : List<dynamic>.from(licenseFiles!.map((x) => x)),
        "identityFiles": identityFiles == null
            ? []
            : List<dynamic>.from(identityFiles!.map((x) => x)),
        "therapeuticApproach": therapeuticApproach,
        "clientPromptExamples": clientPromptExamples,
        "acceptsEmergencyOrCrisis": acceptsEmergencyOrCrisis,
        "acknowledgedProfessionalConduct": acknowledgedProfessionalConduct,
        "applicationStatus": applicationStatus,
        "bio": bio,
        "avatarFileId": avatarFileId,
      };

  @override
  String toString() => '''
TherapistData(
  id: $id,
  isPublic: $isPublic,
  fullName: $fullName,
  professionalTitle: $professionalTitle,
  yearsOfExperience: $yearsOfExperience,
  countryOfPractice: $countryOfPractice,
  consultationType: $consultationType,
  therapeuticApproach: $therapeuticApproach,
  highestQualification: $highestQualification,
  acceptsEmergencyOrCrisis: $acceptsEmergencyOrCrisis
)
''';
}
