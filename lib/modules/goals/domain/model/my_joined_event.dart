import 'dart:convert';

MyJoinedEvents myJoinedEventsFromJson(String str) =>
    MyJoinedEvents.fromJson(json.decode(str));

String myJoinedEventsToJson(MyJoinedEvents data) => json.encode(data.toJson());

class MyJoinedEvents {
  final List<JoinedEventInfo>? data;

  MyJoinedEvents({
    this.data,
  });

  factory MyJoinedEvents.fromJson(Map<String, dynamic> json) => MyJoinedEvents(
        data: json["data"] == null
            ? []
            : List<JoinedEventInfo>.from(
                json["data"]!.map((x) => JoinedEventInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class JoinedEventInfo {
  final String? id;
  final String? userId;
  final String? eventId;
  final String? fullName;
  final String? profileImg;
  final String? eventName;
  final DateTime? eventDate;
  final String? eventTime;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JoinedEventInfo({
    this.id,
    this.userId,
    this.eventId,
    this.fullName,
    this.profileImg,
    this.eventName,
    this.eventDate,
    this.eventTime,
    this.createdAt,
    this.updatedAt,
  });

  factory JoinedEventInfo.fromJson(Map<String, dynamic> json) =>
      JoinedEventInfo(
        id: json["\u0024id"],
        userId: json["user_id"],
        eventId: json["event_id"],
        fullName: json["full_name"],
        profileImg: json["profile_img"],
        eventName: json["event_name"],
        eventDate: json["event_date"] == null
            ? null
            : DateTime.parse(json["event_date"]),
        eventTime: json["event_time"],
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "user_id": userId,
        "event_id": eventId,
        "full_name": fullName,
        "profile_img": profileImg,
        "event_name": eventName,
        "event_date":
            "${eventDate!.year.toString().padLeft(4, '0')}-${eventDate!.month.toString().padLeft(2, '0')}-${eventDate!.day.toString().padLeft(2, '0')}",
        "event_time": eventTime,
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
      };
}
