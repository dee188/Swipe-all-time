import 'dart:convert';

class SysResponse {
  final int? statusCode;
  final bool? success;
  final Data? data;

  SysResponse({
    this.statusCode,
    this.success,
    this.data,
  });

  SysResponse copyWith({
    int? statusCode,
    bool? success,
    Data? data,
  }) =>
      SysResponse(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory SysResponse.fromRawJson(String str) =>
      SysResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SysResponse.fromJson(Map<String, dynamic> json) => SysResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class Data {
  final String? token;
  final DateTime? expireAt;

  Data({
    this.token,
    this.expireAt,
  });

  Data copyWith({
    String? token,
    DateTime? expireAt,
  }) =>
      Data(
        token: token ?? this.token,
        expireAt: expireAt ?? this.expireAt,
      );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        token: json["token"],
        expireAt:
            json["expireAt"] == null ? null : DateTime.parse(json["expireAt"]),
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "expireAt": expireAt?.toIso8601String(),
      };
}
