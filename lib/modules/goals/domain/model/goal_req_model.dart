class GoalRequestModel {
  final String? userId;
  final String? goalId;
  final String? title;
  final String? description;
  final String? type;
  final DateTime? startDate;
  final DateTime? endDate;
  final bool? isReminderEnabled;
  final String? reminderTime;
  final int? frequency;
  final String? profileImg;
  final String? fullName;

  GoalRequestModel({
    this.userId,
    this.goalId,
    this.title,
    this.description,
    this.type,
    this.startDate,
    this.endDate,
    this.isReminderEnabled,
    this.reminderTime,
    this.frequency,
    this.profileImg,
    this.fullName,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};

    if (userId != null) map["userId"] = userId;
    if (goalId != null && goalId!.isNotEmpty) map["goalId"] = goalId;
    if (title != null) map["title"] = title;
    if (description != null) map["description"] = description;
    if (type != null) map["type"] = type;
    if (startDate != null) map["startDate"] = _formatDate(startDate!);
    if (endDate != null) map["endDate"] = _formatDate(endDate!);
    if (isReminderEnabled != null) map["isReminderEnabled"] = isReminderEnabled;
    if (frequency != null) map["frequency"] = frequency;
    if ((isReminderEnabled ?? false) &&
        reminderTime != null &&
        reminderTime!.isNotEmpty) {
      map["reminderTime"] = reminderTime;
    }
    if (profileImg != null) map["profileImg"] = profileImg;
    if (fullName != null) map["fullName"] = fullName;
    return map;
  }

  static String _formatDate(DateTime date) {
    return "${date.year.toString().padLeft(4, '0')}-"
        "${date.month.toString().padLeft(2, '0')}-"
        "${date.day.toString().padLeft(2, '0')}";
  }
}
