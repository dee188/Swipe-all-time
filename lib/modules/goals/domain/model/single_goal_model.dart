import 'dart:convert';

class SingleGoalModel {
  final int? statusCode;
  final bool? success;
  final List<SingleGoalData>? goal;

  SingleGoalModel({
    this.statusCode,
    this.success,
    this.goal,
  });

  SingleGoalModel copyWith({
    int? statusCode,
    bool? success,
    List<SingleGoalData>? goal,
  }) {
    return SingleGoalModel(
      statusCode: statusCode ?? this.statusCode,
      success: success ?? this.success,
      goal: goal ?? this.goal,
    );
  }

  factory SingleGoalModel.fromRawJson(String str) =>
      SingleGoalModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SingleGoalModel.fromJson(Map<String, dynamic> json) {
    return SingleGoalModel(
      statusCode: json["statusCode"],
      success: json["success"],
      goal: json["goal"] == null
          ? []
          : List<SingleGoalData>.from(
              json["goal"].map((x) => SingleGoalData.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "goal": goal == null
            ? []
            : List<dynamic>.from(goal!.map((x) => x.toJson())),
      };
}

class SingleGoalData {
  final String? id;
  final String? userId;
  final String? title;
  final String? description;
  final String? type;
  final int? amount;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isReminderEnabled;
  final String? reminderTime; // ← FIXED to STRING
  final int? frequency;
  final int? participantsCount;
  final String? profileImg;

  SingleGoalData({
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

  SingleGoalData copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? type,
    int? amount,
    DateTime? startDate,
    DateTime? endDate,
    bool? isReminderEnabled,
    String? reminderTime,
    int? frequency,
    int? participantsCount,
    String? profileImg,
  }) {
    return SingleGoalData(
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
  }

  factory SingleGoalData.fromRawJson(String str) =>
      SingleGoalData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SingleGoalData.fromJson(Map<String, dynamic> json) {
    return SingleGoalData(
      id: json["\$id"],
      userId: json["userId"],
      title: json["title"],
      description: json["description"],
      type: json["type"],
      amount: json["amount"],
      startDate:
          json["startDate"] == null ? null : DateTime.parse(json["startDate"]),
      endDate: json["endDate"] == null ? null : DateTime.parse(json["endDate"]),
      isReminderEnabled: json["isReminderEnabled"],
      reminderTime: json["reminderTime"]?.toString(), // ← FIXED HERE
      frequency: json["frequency"],
      participantsCount: json["participantsCount"],
      profileImg: json["profileImg"],
    );
  }

  Map<String, dynamic> toJson() => {
        "\$id": id,
        "userId": userId,
        "title": title,
        "description": description,
        "type": type,
        "amount": amount,
        "startDate": startDate != null
            ? "${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}"
            : null,
        "endDate": endDate != null
            ? "${endDate!.year.toString().padLeft(4, '0')}-${endDate!.month.toString().padLeft(2, '0')}-${endDate!.day.toString().padLeft(2, '0')}"
            : null,
        "isReminderEnabled": isReminderEnabled,
        "reminderTime": reminderTime, // ← Correct for "22:00"
        "frequency": frequency,
        "participantsCount": participantsCount,
        "profileImg": profileImg,
      };
}
