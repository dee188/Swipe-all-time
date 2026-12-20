import 'dart:convert';

class EventsCalenderModel {
  final int? statusCode;
  final bool? success;
  final List<CalenderList>? documents;
  final int? total;
  final String? nextCursor;

  EventsCalenderModel({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  EventsCalenderModel copyWith({
    int? statusCode,
    bool? success,
    List<CalenderList>? documents,
    int? total,
    String? nextCursor,
  }) =>
      EventsCalenderModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory EventsCalenderModel.fromRawJson(String str) =>
      EventsCalenderModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory EventsCalenderModel.fromJson(Map<String, dynamic> json) =>
      EventsCalenderModel(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<CalenderList>.from(
                json["documents"]!.map((x) => CalenderList.fromJson(x))),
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

class CalenderList {
  final String? id;
  final String? eventId;
  final String? eventTitle;
  final DateTime? eventDate;
  final String? eventTime;

  CalenderList({
    this.id,
    this.eventId,
    this.eventTitle,
    this.eventDate,
    this.eventTime,
  });

  CalenderList copyWith({
    String? id,
    String? eventId,
    String? eventTitle,
    DateTime? eventDate,
    String? eventTime,
  }) =>
      CalenderList(
        id: id ?? this.id,
        eventId: eventId ?? this.eventId,
        eventTitle: eventTitle ?? this.eventTitle,
        eventDate: eventDate ?? this.eventDate,
        eventTime: eventTime ?? this.eventTime,
      );

  factory CalenderList.fromRawJson(String str) =>
      CalenderList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory CalenderList.fromJson(Map<String, dynamic> json) => CalenderList(
        id: json["\u0024id"],
        eventId: json["eventId"],
        eventTitle: json["eventTitle"],
        eventDate: json["eventDate"] == null
            ? null
            : DateTime.parse(json["eventDate"]),
        eventTime: json["eventTime"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "eventId": eventId,
        "eventTitle": eventTitle,
        "eventDate":
            "${eventDate!.year.toString().padLeft(4, '0')}-${eventDate!.month.toString().padLeft(2, '0')}-${eventDate!.day.toString().padLeft(2, '0')}",
        "eventTime": eventTime,
      };
}
