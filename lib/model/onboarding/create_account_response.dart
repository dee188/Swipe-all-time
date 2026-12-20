import 'dart:convert';

class CreateAccountResponse {
  final int? statusCode;
  final bool? success;
  final Data? data;

  CreateAccountResponse({
    this.statusCode,
    this.success,
    this.data,
  });

  CreateAccountResponse copyWith({
    int? statusCode,
    bool? success,
    Data? data,
  }) =>
      CreateAccountResponse(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory CreateAccountResponse.fromRawJson(String str) =>
      CreateAccountResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CreateAccountResponse.fromJson(Map<String, dynamic> json) =>
      CreateAccountResponse(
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
  final String? userId;
  final DateTime? expireAt;

  Data({
    this.token,
    this.userId,
    this.expireAt,
  });

  Data copyWith({
    String? token,
    String? userId,
    DateTime? expireAt,
  }) =>
      Data(
        token: token ?? this.token,
        userId: userId ?? this.userId,
        expireAt: expireAt ?? this.expireAt,
      );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        token: json["token"],
        userId: json["userId"],
        expireAt:
            json["expireAt"] == null ? null : DateTime.parse(json["expireAt"]),
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "userId": userId,
        "expireAt": expireAt?.toIso8601String(),
      };
}
