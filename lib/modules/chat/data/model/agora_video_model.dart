import 'dart:convert';

class AgoraVideoRes {
  final int? statusCode;
  final bool? success;
  final String? token;
  final int? expireAt;
  final String? type;
  final String? channel;
  final String? userId;
  final String? role;

  AgoraVideoRes({
    this.statusCode,
    this.success,
    this.token,
    this.expireAt,
    this.type,
    this.channel,
    this.userId,
    this.role,
  });

  AgoraVideoRes copyWith({
    int? statusCode,
    bool? success,
    String? token,
    int? expireAt,
    String? type,
    String? channel,
    String? userId,
    String? role,
  }) =>
      AgoraVideoRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        token: token ?? this.token,
        expireAt: expireAt ?? this.expireAt,
        type: type ?? this.type,
        channel: channel ?? this.channel,
        userId: userId ?? this.userId,
        role: role ?? this.role,
      );

  factory AgoraVideoRes.fromRawJson(String str) =>
      AgoraVideoRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory AgoraVideoRes.fromJson(Map<String, dynamic> json) => AgoraVideoRes(
        statusCode: json["statusCode"],
        success: json["success"],
        token: json["token"],
        expireAt: json["expireAt"],
        type: json["type"],
        channel: json["channel"],
        userId: json["userId"],
        role: json["role"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "token": token,
        "expireAt": expireAt,
        "type": type,
        "channel": channel,
        "userId": userId,
        "role": role,
      };
}
