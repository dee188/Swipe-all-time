import 'dart:convert';

class EventsMembersModel {
  final int? statusCode;
  final bool? success;
  final List<MembersList>? documents;
  final int? total;
  final String? nextCursor;

  EventsMembersModel({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  EventsMembersModel copyWith({
    int? statusCode,
    bool? success,
    List<MembersList>? documents,
    int? total,
    String? nextCursor,
  }) =>
      EventsMembersModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory EventsMembersModel.fromRawJson(String str) =>
      EventsMembersModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory EventsMembersModel.fromJson(Map<String, dynamic> json) =>
      EventsMembersModel(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<MembersList>.from(
                json["documents"]!.map((x) => MembersList.fromJson(x))),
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

class MembersList {
  final String? id;
  final String? userId;
  final String? eventId;
  final String? fullName;
  final String? profileImg;
  final String? eventTitle;
  final DateTime? eventDate;
  final String? eventTime;
  final int? dateJoined;

  MembersList({
    this.id,
    this.userId,
    this.eventId,
    this.fullName,
    this.profileImg,
    this.eventTitle,
    this.eventDate,
    this.eventTime,
    this.dateJoined,
  });

  MembersList copyWith({
    String? id,
    String? userId,
    String? eventId,
    String? fullName,
    String? profileImg,
    String? eventTitle,
    DateTime? eventDate,
    String? eventTime,
    int? dateJoined,
  }) =>
      MembersList(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        eventId: eventId ?? this.eventId,
        fullName: fullName ?? this.fullName,
        profileImg: profileImg ?? this.profileImg,
        eventTitle: eventTitle ?? this.eventTitle,
        eventDate: eventDate ?? this.eventDate,
        eventTime: eventTime ?? this.eventTime,
        dateJoined: dateJoined ?? this.dateJoined,
      );

  factory MembersList.fromRawJson(String str) =>
      MembersList.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MembersList.fromJson(Map<String, dynamic> json) => MembersList(
        id: json["\u0024id"],
        userId: json["userId"],
        eventId: json["eventId"],
        fullName: json["fullName"],
        profileImg: json["profileImg"],
        eventTitle: json["eventTitle"],
        eventDate: json["eventDate"] == null
            ? null
            : DateTime.parse(json["eventDate"]),
        eventTime: json["eventTime"],
        dateJoined: json["dateJoined"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "userId": userId,
        "eventId": eventId,
        "fullName": fullName,
        "profileImg": profileImg,
        "eventTitle": eventTitle,
        "eventDate":
            "${eventDate!.year.toString().padLeft(4, '0')}-${eventDate!.month.toString().padLeft(2, '0')}-${eventDate!.day.toString().padLeft(2, '0')}",
        "eventTime": eventTime,
        "dateJoined": dateJoined,
      };
}
