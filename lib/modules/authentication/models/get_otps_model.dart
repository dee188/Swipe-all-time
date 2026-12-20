import 'dart:convert';

GetOtpsModel getOtpsModelFromJson(String str) =>
    GetOtpsModel.fromJson(json.decode(str));

String getOtpsModelToJson(GetOtpsModel data) => json.encode(data.toJson());

class GetOtpsModel {
  List<OTPsInfo>? data;

  GetOtpsModel({
    this.data,
  });

  factory GetOtpsModel.fromJson(Map<String, dynamic> json) => GetOtpsModel(
        data: json["data"] == null
            ? []
            : List<OTPsInfo>.from(
                json["data"]!.map((x) => OTPsInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class OTPsInfo {
  String? phoneNumber;
  int? code;
  int? expiresAt;
  DateTime? createdAt;
  DateTime? updatedAt;

  OTPsInfo({
    this.phoneNumber,
    this.code,
    this.expiresAt,
    this.createdAt,
    this.updatedAt,
  });

  factory OTPsInfo.fromJson(Map<String, dynamic> json) => OTPsInfo(
        phoneNumber: json["phone_number"],
        code: json["code"],
        expiresAt: json["expires_at"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "phone_number": phoneNumber,
        "code": code,
        "expires_at": expiresAt,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
