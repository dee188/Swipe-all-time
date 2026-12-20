import 'dart:convert';

class NotificationModel {
  final int? statusCode;
  final bool? success;
  final List<NotificationData>? documents;
  final int? total;
  final String? nextCursor;

  NotificationModel({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  NotificationModel copyWith({
    int? statusCode,
    bool? success,
    List<NotificationData>? documents,
    int? total,
    String? nextCursor,
  }) =>
      NotificationModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory NotificationModel.fromRawJson(String str) =>
      NotificationModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory NotificationModel.fromJson(Map<String, dynamic> json) =>
      NotificationModel(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<NotificationData>.from(
                json["documents"]!.map((x) => NotificationData.fromJson(x))),
        total: json["total"],
        nextCursor: json["nextCursor"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "documents": documents == null
            ? []
            : List<dynamic>.from(documents!.map((x) => x.toJson())),
        "total": total,
        "nextCursor": nextCursor,
      };
}

class NotificationData {
  final String? id;
  final String? userId;
  final String? type;
  final String? message;
  final String? status;
  final int? timestamp;
  final NotificationUser? user;

  NotificationData({
    this.id,
    this.userId,
    this.type,
    this.message,
    this.status,
    this.timestamp,
    this.user,
  });

  NotificationData copyWith({
    String? id,
    String? userId,
    String? type,
    String? message,
    String? status,
    int? timestamp,
    NotificationUser? user,
  }) =>
      NotificationData(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        type: type ?? this.type,
        message: message ?? this.message,
        status: status ?? this.status,
        timestamp: timestamp ?? this.timestamp,
        user: user ?? this.user,
      );

  factory NotificationData.fromRawJson(String str) =>
      NotificationData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory NotificationData.fromJson(Map<String, dynamic> json) =>
      NotificationData(
        id: json["\u0024id"],
        userId: json["userId"],
        type: json["type"],
        message: json["message"],
        status: json["status"],
        timestamp: json["timestamp"],
        user: json["user"] == null
            ? null
            : NotificationUser.fromJson(json["user"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "userId": userId,
        "type": type,
        "message": message,
        "status": status,
        "timestamp": timestamp,
        "user": user?.toJson(),
      };
}

class NotificationUser {
  final String? id;
  final String? name;
  final String? profileImg;

  NotificationUser({
    this.id,
    this.name,
    this.profileImg,
  });

  NotificationUser copyWith({
    String? id,
    String? name,
    String? profileImg,
  }) =>
      NotificationUser(
        id: id ?? this.id,
        name: name ?? this.name,
        profileImg: profileImg ?? this.profileImg,
      );

  factory NotificationUser.fromRawJson(String str) =>
      NotificationUser.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory NotificationUser.fromJson(Map<String, dynamic> json) =>
      NotificationUser(
        id: json["\u0024id"],
        name: json["name"],
        profileImg: json["profileImg"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "name": name,
        "profileImg": profileImg,
      };
}
