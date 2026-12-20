import 'dart:convert';

class GoalModel {
  final int? statusCode;
  final bool? success;
  final List<GoalsDocument>? documents;
  final int? total;
  final String? nextCursor;

  GoalModel({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  GoalModel copyWith({
    int? statusCode,
    bool? success,
    List<GoalsDocument>? documents,
    int? total,
    String? nextCursor,
  }) =>
      GoalModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory GoalModel.fromRawJson(String str) =>
      GoalModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GoalModel.fromJson(Map<String, dynamic> json) => GoalModel(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<GoalsDocument>.from(
                json["documents"]!.map((x) => GoalsDocument.fromJson(x))),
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

class GoalsDocument {
  final String? id;
  final String? userId;
  final String? title;
  final String? description;
  final String? type;
  final int? amount;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isReminderEnabled;
  final dynamic reminderTime;
  final int? frequency;
  final int? participantsCount;
  final String? profileImg;

  GoalsDocument({
    this.id,
    this.userId,
    this.title,
    this.description,
    this.type,
    this.amount,
    this.startDate,
    this.endDate,
    this.isReminderEnabled,
    this.reminderTime,
    this.frequency,
    this.participantsCount,
    this.profileImg,
  });

  GoalsDocument copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? type,
    int? amount,
    DateTime? startDate,
    DateTime? endDate,
    bool? isReminderEnabled,
    dynamic reminderTime,
    int? frequency,
    int? participantsCount,
    String? profileImg,
  }) =>
      GoalsDocument(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        description: description ?? this.description,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
        isReminderEnabled: isReminderEnabled ?? this.isReminderEnabled,
        reminderTime: reminderTime ?? this.reminderTime,
        frequency: frequency ?? this.frequency,
        participantsCount: participantsCount ?? this.participantsCount,
        profileImg: profileImg ?? this.profileImg,
      );

  factory GoalsDocument.fromRawJson(String str) =>
      GoalsDocument.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory GoalsDocument.fromJson(Map<String, dynamic> json) => GoalsDocument(
        id: json["\u0024id"],
        userId: json["userId"],
        title: json["title"],
        description: json["description"],
        type: json["type"],
        amount: json["amount"],
        startDate: json["startDate"] == null
            ? null
            : DateTime.parse(json["startDate"]),
        endDate:
            json["endDate"] == null ? null : DateTime.parse(json["endDate"]),
        isReminderEnabled: json["isReminderEnabled"],
        reminderTime: json["reminderTime"],
        frequency: json["frequency"],
        participantsCount: json["participantsCount"],
        profileImg: json["profileImg"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "userId": userId,
        "title": title,
        "description": description,
        "type": type,
        "amount": amount,
        "startDate": startDate == null
            ? null
            : "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}",
        "endDate": endDate == null
            ? null
            : "${endDate!.year.toString().padLeft(4, '0')}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}",
        "isReminderEnabled": isReminderEnabled,
        "reminderTime": reminderTime,
        "frequency": frequency,
        "participantsCount": participantsCount,
        "profileImg": profileImg,
      };
}
