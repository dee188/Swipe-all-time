import 'dart:convert';

class SettingsModel {
  final int? statusCode;
  final bool? success;
  final List<SettingsData>? data;

  SettingsModel({
    this.statusCode,
    this.success,
    this.data,
  });

  SettingsModel copyWith({
    int? statusCode,
    bool? success,
    List<SettingsData>? data,
  }) =>
      SettingsModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory SettingsModel.fromRawJson(String str) =>
      SettingsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SettingsModel.fromJson(Map<String, dynamic> json) => SettingsModel(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<SettingsData>.from(
                json["data"]!.map((x) => SettingsData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class SettingsData {
  final String? id;
  final bool? isUserVerified;
  final PhoneStatus? phoneStatus;
  final bool? hideGoals;
  final bool? pauseProfile;
  final bool? onlyVerifiedMatch;

  SettingsData({
    this.id,
    this.isUserVerified,
    this.phoneStatus,
    this.hideGoals,
    this.pauseProfile,
    this.onlyVerifiedMatch,
  });

  SettingsData copyWith({
    String? id,
    bool? isUserVerified,
    PhoneStatus? phoneStatus,
    bool? hideGoals,
    bool? pauseProfile,
    bool? onlyVerifiedMatch,
  }) =>
      SettingsData(
        id: id ?? this.id,
        isUserVerified: isUserVerified ?? this.isUserVerified,
        phoneStatus: phoneStatus ?? this.phoneStatus,
        hideGoals: hideGoals ?? this.hideGoals,
        pauseProfile: pauseProfile ?? this.pauseProfile,
        onlyVerifiedMatch: onlyVerifiedMatch ?? this.onlyVerifiedMatch,
      );

  factory SettingsData.fromRawJson(String str) =>
      SettingsData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SettingsData.fromJson(Map<String, dynamic> json) => SettingsData(
        id: json["\u0024id"],
        isUserVerified: json["isUserVerified"],
        phoneStatus: json["phoneStatus"] == null
            ? null
            : PhoneStatus.fromJson(json["phoneStatus"]),
        hideGoals: json["hideGoals"],
        pauseProfile: json["pauseProfile"],
        onlyVerifiedMatch: json["onlyVerifiedMatch"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "isUserVerified": isUserVerified,
        "phoneStatus": phoneStatus?.toJson(),
        "hideGoals": hideGoals,
        "pauseProfile": pauseProfile,
        "onlyVerifiedMatch": onlyVerifiedMatch,
      };
}

class PhoneStatus {
  final String? phone;
  final bool? status;

  PhoneStatus({
    this.phone,
    this.status,
  });

  PhoneStatus copyWith({
    String? phone,
    bool? status,
  }) =>
      PhoneStatus(
        phone: phone ?? this.phone,
        status: status ?? this.status,
      );

  factory PhoneStatus.fromRawJson(String str) =>
      PhoneStatus.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PhoneStatus.fromJson(Map<String, dynamic> json) => PhoneStatus(
        phone: json["phone"],
        status: json["status"],
      );

  Map<String, dynamic> toJson() => {
        "phone": phone,
        "status": status,
      };
}
