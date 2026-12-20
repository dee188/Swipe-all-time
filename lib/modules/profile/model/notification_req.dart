import 'dart:convert';

import 'package:swipe/modules/profile/model/notification_settings_model.dart';

enum PatchScope { fullInfo, userIdOnly, fcmTokenOnly }

enum DevicePlatform { iOS, android, web, unknown }

String platformToString(DevicePlatform p) {
  switch (p) {
    case DevicePlatform.iOS:
      return "iOS";
    case DevicePlatform.android:
      return "Android";
    case DevicePlatform.web:
      return "Web";
    default:
      return "Unknown";
  }
}

class NotificationPatchRequest {
  final String userId;
  final String token;
  final DevicePlatform platform;
  final String deviceId;
  final String deviceName;
  final String appVersion;

  final bool turnOnAllNotifications;
  final bool turnOffAllNotifications;
  final bool specialOfferNotifications;
  final bool appUpdateNotifications;
  final bool likesNotifications;
  final bool matchNotifications;
  final bool chatNotifications;
  final bool eventNotifications;

  NotificationPatchRequest({
    required this.userId,
    required this.token,
    required this.platform,
    required this.deviceId,
    required this.deviceName,
    required this.appVersion,
    required this.turnOnAllNotifications,
    required this.turnOffAllNotifications,
    required this.specialOfferNotifications,
    required this.appUpdateNotifications,
    required this.likesNotifications,
    required this.matchNotifications,
    required this.chatNotifications,
    required this.eventNotifications,
  });

  /// Handy builder that merges your existing NotificationInfo toggles with device/session info
  factory NotificationPatchRequest.fromInfo({
    required String userId,
    required String token,
    required DevicePlatform platform,
    required String deviceId,
    required String deviceName,
    required String appVersion,
    required NotificationInfo info,
  }) {
    return NotificationPatchRequest(
      userId: userId,
      token: token,
      platform: platform,
      deviceId: deviceId,
      deviceName: deviceName,
      appVersion: appVersion,
      turnOnAllNotifications: info.turnOnAllNotifications ?? false,
      turnOffAllNotifications: info.turnOffAllNotifications ?? false,
      specialOfferNotifications: info.specialOfferNotifications ?? false,
      appUpdateNotifications: info.appUpdateNotifications ?? false,
      likesNotifications: info.likesNotifications ?? false,
      matchNotifications: info.matchNotifications ?? false,
      chatNotifications: info.chatNotifications ?? false,
      eventNotifications: info.eventNotifications ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        "userId": userId,
        "token": token,
        "platform": platformToString(platform),
        "deviceId": deviceId,
        "deviceName": deviceName,
        "appVersion": appVersion,
        "turnOnAllNotifications": turnOnAllNotifications,
        "turnOffAllNotifications": turnOffAllNotifications,
        "specialOfferNotifications": specialOfferNotifications,
        "appUpdateNotifications": appUpdateNotifications,
        "likesNotifications": likesNotifications,
        "matchNotifications": matchNotifications,
        "chatNotifications": chatNotifications,
        "eventNotifications": eventNotifications,
      };

  String toRawJson() => json.encode(toJson());
}
