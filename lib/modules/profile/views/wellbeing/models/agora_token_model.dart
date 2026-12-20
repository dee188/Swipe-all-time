import 'dart:convert';

class AgoraTokenModel {
  final int? statusCode;
  final bool? success;
  final String? token;
  final int? expireAt;
  final String? type;
  final String? uid;

  AgoraTokenModel({
    this.statusCode,
    this.success,
    this.token,
    this.expireAt,
    this.type,
    this.uid,
  });

  AgoraTokenModel copyWith({
    int? statusCode,
    bool? success,
    String? token,
    int? expireAt,
    String? type,
    String? uid,
  }) =>
      AgoraTokenModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        token: token ?? this.token,
        expireAt: expireAt ?? this.expireAt,
        type: type ?? this.type,
        uid: uid ?? this.uid,
      );

  factory AgoraTokenModel.fromRawJson(String str) =>
      AgoraTokenModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AgoraTokenModel.fromJson(Map<String, dynamic> json) =>
      AgoraTokenModel(
        statusCode: json["statusCode"],
        success: json["success"],
        token: json["token"],
        expireAt: json["expireAt"],
        type: json["type"],
        uid: json["uid"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "token": token,
        "expireAt": expireAt,
        "type": type,
        "uid": uid,
      };
}
