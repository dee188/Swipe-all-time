import 'dart:convert';

class BasicInfoModel {
  final int? statusCode;
  final bool? success;
  final BasicInfoData? data;

  BasicInfoModel({
    this.statusCode,
    this.success,
    this.data,
  });

  BasicInfoModel copyWith({
    int? statusCode,
    bool? success,
    BasicInfoData? data,
  }) =>
      BasicInfoModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory BasicInfoModel.fromRawJson(String str) =>
      BasicInfoModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BasicInfoModel.fromJson(Map<String, dynamic> json) => BasicInfoModel(
        statusCode: json["statusCode"],
        success: json["success"],
        data:
            json["data"] == null ? null : BasicInfoData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class BasicInfoData {
  final String? id;
  final String? name;
  final String? username;
  final String? zodiacSign;
  final String? gender;
  final DateTime? dateOfBirth;
  final String? profileImg;
  final Stats? stats;

  BasicInfoData({
    this.id,
    this.name,
    this.username,
    this.zodiacSign,
    this.gender,
    this.dateOfBirth,
    this.profileImg,
    this.stats,
  });

  BasicInfoData copyWith({
    String? id,
    String? name,
    String? username,
    String? zodiacSign,
    String? gender,
    DateTime? dateOfBirth,
    String? profileImg,
    Stats? stats,
  }) =>
      BasicInfoData(
        id: id ?? this.id,
        name: name ?? this.name,
        username: username ?? this.username,
        zodiacSign: zodiacSign ?? this.zodiacSign,
        gender: gender ?? this.gender,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        profileImg: profileImg ?? this.profileImg,
        stats: stats ?? this.stats,
      );

  factory BasicInfoData.fromRawJson(String str) =>
      BasicInfoData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory BasicInfoData.fromJson(Map<String, dynamic> json) => BasicInfoData(
        id: json["\u0024id"],
        name: json["name"],
        username: json["username"],
        zodiacSign: json["zodiacSign"],
        gender: json['gender'],
        dateOfBirth: json["dateOfBirth"] == null
            ? null
            : DateTime.parse(json["dateOfBirth"]),
        profileImg: json["profileImg"],
        stats: json["stats"] == null ? null : Stats.fromJson(json["stats"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "name": name,
        "username": username,
        "zodiacSign": zodiacSign,
        "gender": gender,
        "dateOfBirth":
            "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "profileImg": profileImg,
        "stats": stats?.toJson(),
      };
}

class Stats {
  final int? reaches;
  final int? matches;

  Stats({
    this.reaches,
    this.matches,
  });

  Stats copyWith({
    int? reaches,
    int? matches,
  }) =>
      Stats(
        reaches: reaches ?? this.reaches,
        matches: matches ?? this.matches,
      );

  factory Stats.fromRawJson(String str) => Stats.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
        reaches: json["reaches"],
        matches: json["matches"],
      );

  Map<String, dynamic> toJson() => {
        "reaches": reaches,
        "matches": matches,
      };
}
