import 'dart:convert';

NotificationSettingsModel notificationSettingsModelFromJson(String str) =>
    NotificationSettingsModel.fromJson(json.decode(str));

String notificationSettingsModelToJson(NotificationSettingsModel data) =>
    json.encode(data.toJson());

class NotificationSettingsModel {
  final int? statusCode;
  final bool? success;
  final List<NotificationInfo>? data;

  NotificationSettingsModel({
    this.statusCode,
    this.success,
    this.data,
  });

  NotificationSettingsModel copyWith({
    int? statusCode,
    bool? success,
    List<NotificationInfo>? data,
  }) =>
      NotificationSettingsModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory NotificationSettingsModel.fromJson(Map<String, dynamic> json) =>
      NotificationSettingsModel(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<NotificationInfo>.from(
                json["data"].map((x) => NotificationInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class NotificationInfo {
  final String? id;
  final List<String>? fcmTokens;
  final bool? turnOnAllNotifications;
  final bool? turnOffAllNotifications;
  final bool? eventNotifications;
  final bool? chatNotifications;
  final bool? matchNotifications;
  final bool? likesNotifications;
  final bool? specialOfferNotifications;
  final bool? appUpdateNotifications;

  NotificationInfo({
    this.id,
    this.fcmTokens,
    this.turnOnAllNotifications,
    this.turnOffAllNotifications,
    this.eventNotifications,
    this.chatNotifications,
    this.matchNotifications,
    this.likesNotifications,
    this.specialOfferNotifications,
    this.appUpdateNotifications,
  });

  NotificationInfo copyWith({
    String? id,
    List<String>? fcmTokens,
    bool? turnOnAllNotifications,
    bool? turnOffAllNotifications,
    bool? eventNotifications,
    bool? chatNotifications,
    bool? matchNotifications,
    bool? likesNotifications,
    bool? specialOfferNotifications,
    bool? appUpdateNotifications,
  }) =>
      NotificationInfo(
        id: id ?? this.id,
        fcmTokens: fcmTokens ?? this.fcmTokens,
        turnOnAllNotifications:
            turnOnAllNotifications ?? this.turnOnAllNotifications,
        turnOffAllNotifications:
            turnOffAllNotifications ?? this.turnOffAllNotifications,
        eventNotifications: eventNotifications ?? this.eventNotifications,
        chatNotifications: chatNotifications ?? this.chatNotifications,
        matchNotifications: matchNotifications ?? this.matchNotifications,
        likesNotifications: likesNotifications ?? this.likesNotifications,
        specialOfferNotifications:
            specialOfferNotifications ?? this.specialOfferNotifications,
        appUpdateNotifications:
            appUpdateNotifications ?? this.appUpdateNotifications,
      );

  factory NotificationInfo.fromJson(Map<String, dynamic> json) =>
      NotificationInfo(
        id: json["\$id"],
        fcmTokens: json["fcmTokens"] == null
            ? []
            : List<String>.from(json["fcmTokens"].map((x) => x)),
        turnOnAllNotifications: json["turnOnAllNotifications"],
        turnOffAllNotifications: json["turnOffAllNotifications"],
        eventNotifications: json["eventNotifications"],
        chatNotifications: json["chatNotifications"],
        matchNotifications: json["matchNotifications"],
        likesNotifications: json["likesNotifications"],
        specialOfferNotifications: json["specialOfferNotifications"],
        appUpdateNotifications: json["appUpdateNotifications"],
      );

  Map<String, dynamic> toJson() => {
        "\$id": id,
        "fcmTokens": fcmTokens == null
            ? []
            : List<dynamic>.from(fcmTokens!.map((x) => x)),
        "turnOnAllNotifications": turnOnAllNotifications,
        "turnOffAllNotifications": turnOffAllNotifications,
        "eventNotifications": eventNotifications,
        "chatNotifications": chatNotifications,
        "matchNotifications": matchNotifications,
        "likesNotifications": likesNotifications,
        "specialOfferNotifications": specialOfferNotifications,
        "appUpdateNotifications": appUpdateNotifications,
      };
}
