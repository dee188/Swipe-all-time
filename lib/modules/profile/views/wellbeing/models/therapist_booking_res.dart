import 'dart:convert';

class TherapistBookingRes {
  final int? statusCode;
  final bool? success;
  final TherapistBookingData? data;

  TherapistBookingRes({
    this.statusCode,
    this.success,
    this.data,
  });

  TherapistBookingRes copyWith({
    int? statusCode,
    bool? success,
    TherapistBookingData? data,
  }) =>
      TherapistBookingRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory TherapistBookingRes.fromRawJson(String str) =>
      TherapistBookingRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistBookingRes.fromJson(Map<String, dynamic> json) =>
      TherapistBookingRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? null
            : TherapistBookingData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class TherapistBookingData {
  final String? bookingId;
  final TherapistInfo? therapist;
  final TherapistSchedule? schedule;
  final int? priceCents;
  final String? currency;
  final String? status;
  final String? paymentStatus;

  TherapistBookingData({
    this.bookingId,
    this.therapist,
    this.schedule,
    this.priceCents,
    this.currency,
    this.status,
    this.paymentStatus,
  });

  TherapistBookingData copyWith({
    String? bookingId,
    TherapistInfo? therapist,
    TherapistSchedule? schedule,
    int? priceCents,
    String? currency,
    String? status,
    String? paymentStatus,
  }) =>
      TherapistBookingData(
        bookingId: bookingId ?? this.bookingId,
        therapist: therapist ?? this.therapist,
        schedule: schedule ?? this.schedule,
        priceCents: priceCents ?? this.priceCents,
        currency: currency ?? this.currency,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
      );

  factory TherapistBookingData.fromRawJson(String str) =>
      TherapistBookingData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistBookingData.fromJson(Map<String, dynamic> json) =>
      TherapistBookingData(
        bookingId: json["bookingId"],
        therapist: json["therapist"] == null
            ? null
            : TherapistInfo.fromJson(json["therapist"]),
        schedule: json["schedule"] == null
            ? null
            : TherapistSchedule.fromJson(json["schedule"]),
        priceCents: json["priceCents"],
        currency: json["currency"],
        status: json["status"],
        paymentStatus: json["paymentStatus"],
      );

  Map<String, dynamic> toJson() => {
        "bookingId": bookingId,
        "therapist": therapist?.toJson(),
        "schedule": schedule?.toJson(),
        "priceCents": priceCents,
        "currency": currency,
        "status": status,
        "paymentStatus": paymentStatus,
      };
}

class TherapistSchedule {
  final DateTime? startAt;
  final DateTime? endAt;
  final int? durationMins;
  final String? timezone;
  final String? display;

  TherapistSchedule({
    this.startAt,
    this.endAt,
    this.durationMins,
    this.timezone,
    this.display,
  });

  TherapistSchedule copyWith({
    DateTime? startAt,
    DateTime? endAt,
    int? durationMins,
    String? timezone,
    String? display,
  }) =>
      TherapistSchedule(
        startAt: startAt ?? this.startAt,
        endAt: endAt ?? this.endAt,
        durationMins: durationMins ?? this.durationMins,
        timezone: timezone ?? this.timezone,
        display: display ?? this.display,
      );

  factory TherapistSchedule.fromRawJson(String str) =>
      TherapistSchedule.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistSchedule.fromJson(Map<String, dynamic> json) =>
      TherapistSchedule(
        startAt:
            json["startAt"] == null ? null : DateTime.parse(json["startAt"]),
        endAt: json["endAt"] == null ? null : DateTime.parse(json["endAt"]),
        durationMins: json["durationMins"],
        timezone: json["timezone"],
        display: json["display"],
      );

  Map<String, dynamic> toJson() => {
        "startAt": startAt?.toIso8601String(),
        "endAt": endAt?.toIso8601String(),
        "durationMins": durationMins,
        "timezone": timezone,
        "display": display,
      };
}

class TherapistInfo {
  final String? id;
  final String? fullName;
  final String? professionalTitle;
  final dynamic avatarFileId;
  final int? rateCentsPerHour;

  TherapistInfo({
    this.id,
    this.fullName,
    this.professionalTitle,
    this.avatarFileId,
    this.rateCentsPerHour,
  });

  TherapistInfo copyWith({
    String? id,
    String? fullName,
    String? professionalTitle,
    dynamic avatarFileId,
    int? rateCentsPerHour,
  }) =>
      TherapistInfo(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        professionalTitle: professionalTitle ?? this.professionalTitle,
        avatarFileId: avatarFileId ?? this.avatarFileId,
        rateCentsPerHour: rateCentsPerHour ?? this.rateCentsPerHour,
      );

  factory TherapistInfo.fromRawJson(String str) =>
      TherapistInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistInfo.fromJson(Map<String, dynamic> json) => TherapistInfo(
        id: json["id"],
        fullName: json["fullName"],
        professionalTitle: json["professionalTitle"],
        avatarFileId: json["avatarFileId"],
        rateCentsPerHour: json["rateCentsPerHour"],
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "fullName": fullName,
        "professionalTitle": professionalTitle,
        "avatarFileId": avatarFileId,
        "rateCentsPerHour": rateCentsPerHour,
      };
}
