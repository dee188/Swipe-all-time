// To parse this JSON data:
// final authResponse = authResponseFromJson(jsonString);

import 'dart:convert';

AuthResponse authResponseFromJson(String str) =>
    AuthResponse.fromJson(json.decode(str));

String authResponseToJson(AuthResponse data) => json.encode(data.toJson());

class AuthResponse {
  final int? statusCode;
  final bool? success;
  final AuthInfo? data;

  AuthResponse({
    this.statusCode,
    this.success,
    this.data,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null ? null : AuthInfo.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class AuthInfo {
  final String? userId;
  final String? name;
  final String? email;
  final String? phone;
  final String? token;
  final String? expireAt;
  final bool? isNewAccount;
  final String? profileCompletion;

  AuthInfo({
    this.userId,
    this.name,
    this.email,
    this.phone,
    this.token,
    this.expireAt,
    this.isNewAccount,
    this.profileCompletion,
  });

  AuthInfo copyWith({
    String? userId,
    String? name,
    String? email,
    String? phone,
    String? token,
    String? expireAt,
    bool? isNewAccount,
    String? profileCompletion,
  }) =>
      AuthInfo(
        userId: userId ?? this.userId,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        token: token ?? this.token,
        expireAt: expireAt ?? this.expireAt,
        isNewAccount: isNewAccount ?? this.isNewAccount,
        profileCompletion: profileCompletion ?? this.profileCompletion,
      );

  factory AuthInfo.fromJson(Map<String, dynamic> json) => AuthInfo(
        userId: json["userid"],
        name: json["name"],
        email: json["email"],
        phone: json["phone"],
        token: json["token"],
        expireAt: json["expireAt"],
        isNewAccount: json["isNewAccount"],
        profileCompletion: json["profileCompletion"],
      );

  Map<String, dynamic> toJson() => {
        "userid": userId,
        "name": name,
        "email": email,
        "phone": phone,
        "token": token,
        "expireAt": expireAt,
        "isNewAccount": isNewAccount,
        "profileCompletion": profileCompletion,
      };
}
