import 'dart:convert';

class DiscoverTherapistRes {
  final int? statusCode;
  final bool? success;
  final DiscoverTherapistData? data;

  DiscoverTherapistRes({
    this.statusCode,
    this.success,
    this.data,
  });

  DiscoverTherapistRes copyWith({
    int? statusCode,
    bool? success,
    DiscoverTherapistData? data,
  }) =>
      DiscoverTherapistRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory DiscoverTherapistRes.fromRawJson(String str) =>
      DiscoverTherapistRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DiscoverTherapistRes.fromJson(Map<String, dynamic> json) =>
      DiscoverTherapistRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? null
            : DiscoverTherapistData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class DiscoverTherapistData {
  final List<DiscoverTherapistList>? therapists;
  final PageInfo? pageInfo;
  final AvailabilityWindow? availabilityWindow;

  DiscoverTherapistData({
    this.therapists,
    this.pageInfo,
    this.availabilityWindow,
  });

  DiscoverTherapistData copyWith({
    List<DiscoverTherapistList>? therapists,
    PageInfo? pageInfo,
    AvailabilityWindow? availabilityWindow,
  }) =>
      DiscoverTherapistData(
        therapists: therapists ?? this.therapists,
        pageInfo: pageInfo ?? this.pageInfo,
        availabilityWindow: availabilityWindow ?? this.availabilityWindow,
      );

  factory DiscoverTherapistData.fromRawJson(String str) =>
      DiscoverTherapistData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DiscoverTherapistData.fromJson(Map<String, dynamic> json) =>
      DiscoverTherapistData(
        therapists: json["therapists"] == null
            ? []
            : List<DiscoverTherapistList>.from(json["therapists"]!
                .map((x) => DiscoverTherapistList.fromJson(x))),
        pageInfo: json["pageInfo"] == null
            ? null
            : PageInfo.fromJson(json["pageInfo"]),
        availabilityWindow: json["availabilityWindow"] == null
            ? null
            : AvailabilityWindow.fromJson(json["availabilityWindow"]),
      );

  Map<String, dynamic> toJson() => {
        "therapists": therapists == null
            ? []
            : List<dynamic>.from(therapists!.map((x) => x.toJson())),
        "pageInfo": pageInfo?.toJson(),
        "availabilityWindow": availabilityWindow?.toJson(),
      };
}

class AvailabilityWindow {
  final DateTime? from;
  final DateTime? to;

  AvailabilityWindow({
    this.from,
    this.to,
  });

  AvailabilityWindow copyWith({
    DateTime? from,
    DateTime? to,
  }) =>
      AvailabilityWindow(
        from: from ?? this.from,
        to: to ?? this.to,
      );

  factory AvailabilityWindow.fromRawJson(String str) =>
      AvailabilityWindow.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AvailabilityWindow.fromJson(Map<String, dynamic> json) =>
      AvailabilityWindow(
        from: json["from"] == null ? null : DateTime.parse(json["from"]),
        to: json["to"] == null ? null : DateTime.parse(json["to"]),
      );

  Map<String, dynamic> toJson() => {
        "from": from?.toIso8601String(),
        "to": to?.toIso8601String(),
      };
}

class PageInfo {
  final int? total;
  final String? nextCursor;

  PageInfo({
    this.total,
    this.nextCursor,
  });

  PageInfo copyWith({
    int? total,
    String? nextCursor,
  }) =>
      PageInfo(
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory PageInfo.fromRawJson(String str) =>
      PageInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PageInfo.fromJson(Map<String, dynamic> json) => PageInfo(
        total: json["total"],
        nextCursor: json["nextCursor"],
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "nextCursor": nextCursor,
      };
}

class DiscoverTherapistList {
  final String? id;
  final String? fullName;
  final String? professionalTitle;
  final double? rating;
  final int? rateCentsPerHour;
  final String? consultationType;
  final List<String>? specializations;
  final List<String>? languagesSpoken;
  final List<String>? sessionModes;
  final dynamic avatarFileId;
  final DateTime? nextAvailableUtc;
  final String? nextAvailableLabel;
  final String? priceDisplay;
  final String? countryOfPractice;
  final String? stateOfPractice;
  final String? cityOfPractice;
  final int? yearsOfExperience;

  DiscoverTherapistList({
    this.id,
    this.fullName,
    this.professionalTitle,
    this.rating,
    this.rateCentsPerHour,
    this.consultationType,
    this.specializations,
    this.languagesSpoken,
    this.sessionModes,
    this.avatarFileId,
    this.nextAvailableUtc,
    this.nextAvailableLabel,
    this.priceDisplay,
    this.countryOfPractice,
    this.stateOfPractice,
    this.cityOfPractice,
    this.yearsOfExperience,
  });

  DiscoverTherapistList copyWith({
    String? id,
    String? fullName,
    String? professionalTitle,
    double? rating,
    int? rateCentsPerHour,
    String? consultationType,
    List<String>? specializations,
    List<String>? languagesSpoken,
    List<String>? sessionModes,
    dynamic avatarFileId,
    DateTime? nextAvailableUtc,
    String? nextAvailableLabel,
    String? priceDisplay,
    String? countryOfPractice,
    String? stateOfPractice,
    String? cityOfPractice,
    int? yearsOfExperience,
  }) =>
      DiscoverTherapistList(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        professionalTitle: professionalTitle ?? this.professionalTitle,
        rating: rating ?? this.rating,
        rateCentsPerHour: rateCentsPerHour ?? this.rateCentsPerHour,
        consultationType: consultationType ?? this.consultationType,
        specializations: specializations ?? this.specializations,
        languagesSpoken: languagesSpoken ?? this.languagesSpoken,
        sessionModes: sessionModes ?? this.sessionModes,
        avatarFileId: avatarFileId ?? this.avatarFileId,
        nextAvailableUtc: nextAvailableUtc ?? this.nextAvailableUtc,
        nextAvailableLabel: nextAvailableLabel ?? this.nextAvailableLabel,
        priceDisplay: priceDisplay ?? this.priceDisplay,
        countryOfPractice: countryOfPractice ?? this.countryOfPractice,
        stateOfPractice: stateOfPractice ?? this.stateOfPractice,
        cityOfPractice: cityOfPractice ?? this.cityOfPractice,
        yearsOfExperience: yearsOfExperience ?? this.yearsOfExperience,
      );

  factory DiscoverTherapistList.fromRawJson(String str) =>
      DiscoverTherapistList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory DiscoverTherapistList.fromJson(Map<String, dynamic> json) =>
      DiscoverTherapistList(
        id: json["id"],
        fullName: json["fullName"],
        professionalTitle: json["professionalTitle"],
        rating: json["rating"]?.toDouble(),
        rateCentsPerHour: json["rateCentsPerHour"],
        consultationType: json["consultationType"],
        specializations: json["specializations"] == null
            ? []
            : List<String>.from(json["specializations"]!.map((x) => x)),
        languagesSpoken: json["languagesSpoken"] == null
            ? []
            : List<String>.from(json["languagesSpoken"]!.map((x) => x)),
        sessionModes: json["sessionModes"] == null
            ? []
            : List<String>.from(json["sessionModes"]!.map((x) => x)),
        avatarFileId: json["avatarFileId"],
        nextAvailableUtc: json["nextAvailableUtc"] == null
            ? null
            : DateTime.parse(json["nextAvailableUtc"]),
        nextAvailableLabel: json["nextAvailableLabel"],
        priceDisplay: json["priceDisplay"],
        countryOfPractice: json["countryOfPractice"],
        stateOfPractice: json["stateOfPractice"],
        cityOfPractice: json["cityOfPractice"],
        yearsOfExperience: json["yearsOfExperience"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "fullName": fullName,
        "professionalTitle": professionalTitle,
        "rating": rating,
        "rateCentsPerHour": rateCentsPerHour,
        "consultationType": consultationType,
        "specializations": specializations == null
            ? []
            : List<dynamic>.from(specializations!.map((x) => x)),
        "languagesSpoken": languagesSpoken == null
            ? []
            : List<dynamic>.from(languagesSpoken!.map((x) => x)),
        "sessionModes": sessionModes == null
            ? []
            : List<dynamic>.from(sessionModes!.map((x) => x)),
        "avatarFileId": avatarFileId,
        "nextAvailableUtc": nextAvailableUtc?.toIso8601String(),
        "nextAvailableLabel": nextAvailableLabel,
        "priceDisplay": priceDisplay,
        "countryOfPractice": countryOfPractice,
        "stateOfPractice": stateOfPractice,
        "cityOfPractice": cityOfPractice,
        "yearsOfExperience": yearsOfExperience,
      };
}
