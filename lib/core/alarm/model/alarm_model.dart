// Alarm model class
import 'dart:convert';

class Alarm {
  final int id;
  final DateTime scheduledTime;
  final String title;
  final String body;
  final bool isActive;
  final bool repeat;
  final List<int> repeatDays;

  Alarm({
    required this.id,
    required this.scheduledTime,
    required this.title,
    required this.body,
    required this.isActive,
    this.repeat = false,
    this.repeatDays = const [],
  });

  // Create a copy of the alarm with optional modifications
  Alarm copyWith({
    int? id,
    DateTime? scheduledTime,
    String? title,
    String? body,
    bool? isActive,
    bool? repeat,
    List<int>? repeatDays,
  }) {
    return Alarm(
      id: id ?? this.id,
      scheduledTime: scheduledTime ?? this.scheduledTime,
      title: title ?? this.title,
      body: body ?? this.body,
      isActive: isActive ?? this.isActive,
      repeat: repeat ?? this.repeat,
      repeatDays: repeatDays ?? this.repeatDays,
    );
  }

  // Convert alarm to JSON for storage
  String toJson() {
    return '{'
        '"id":$id,'
        '"scheduledTime":"${scheduledTime.toIso8601String()}",'
        '"title":"$title",'
        '"body":"$body",'
        '"isActive":$isActive,'
        '"repeat":$repeat,'
        '"repeatDays":${repeatDays.toString()}'
        '}';
  }

  // Create alarm from JSON
  factory Alarm.fromJson(String jsonString) {
    final Map<String, dynamic> json = jsonDecode(jsonString);
    return Alarm(
      id: json['id'],
      scheduledTime: DateTime.parse(json['scheduledTime']),
      title: json['title'],
      body: json['body'],
      isActive: json['isActive'],
      repeat: json['repeat'],
      repeatDays: List<int>.from(json['repeatDays']),
    );
  }
}
