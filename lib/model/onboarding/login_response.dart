import 'dart:convert';

class LoginResponse {
  final int? statusCode;
  final bool? success;
  final LoginData? data;

  LoginResponse({
    this.statusCode,
    this.success,
    this.data,
  });

  LoginResponse copyWith({
    int? statusCode,
    bool? success,
    LoginData? data,
  }) =>
      LoginResponse(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory LoginResponse.fromRawJson(String str) =>
      LoginResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null ? null : LoginData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class LoginData {
  final String? token;
  final String? userId;
  final String? profileCompletion;
  final DateTime? expireAt;

  LoginData({
    this.token,
    this.userId,
    this.profileCompletion,
    this.expireAt,
  });

  LoginData copyWith({
    String? token,
    String? userId,
    String? profileCompletion,
    DateTime? expireAt,
  }) =>
      LoginData(
        token: token ?? this.token,
        userId: userId ?? this.userId,
        profileCompletion: profileCompletion ?? this.profileCompletion,
        expireAt: expireAt ?? this.expireAt,
      );

  factory LoginData.fromRawJson(String str) =>
      LoginData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory LoginData.fromJson(Map<String, dynamic> json) => LoginData(
        token: json["token"],
        userId: json["userId"],
        profileCompletion: json["profileCompletion"],
        expireAt:
            json["expireAt"] == null ? null : DateTime.parse(json["expireAt"]),
      );

  Map<String, dynamic> toJson() => {
        "token": token,
        "userId": userId,
        "profileCompletion": profileCompletion,
        "expireAt": expireAt?.toIso8601String(),
      };
}
