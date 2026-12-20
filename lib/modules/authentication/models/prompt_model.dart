import 'dart:convert';

PromptModel promptModelFromJson(String str) =>
    PromptModel.fromJson(json.decode(str));

String promptModelToJson(PromptModel data) => json.encode(data.toJson());

class PromptModel {
  List<PromptInfo>? data;
  final bool? isLoading;

  PromptModel({
    this.data,
    this.isLoading,
  });

  PromptModel copyWith({
    List<PromptInfo>? data,
    bool? isLoading,
  }) =>
      PromptModel(
        data: data ?? this.data,
        isLoading: isLoading ?? this.isLoading,
      );

  factory PromptModel.fromJson(Map<String, dynamic> json) => PromptModel(
        data: json["data"] == null
            ? []
            : List<PromptInfo>.from(
                json["data"]!.map((x) => PromptInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class PromptInfo {
  String? id;
  String? topic;
  String? type;
  String? promptQuestion;
  String? promptAnswer;
  DateTime? createdAt;
  DateTime? updatedAt;

  PromptInfo({
    this.id,
    this.topic,
    this.type,
    this.promptQuestion,
    this.promptAnswer,
    this.createdAt,
    this.updatedAt,
  });

  PromptInfo copyWith({
    String? id,
    String? topic,
    String? type,
    String? promptQuestion,
    String? promptAnswer,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      PromptInfo(
        id: id ?? this.id,
        topic: topic ?? this.topic,
        type: type ?? this.type,
        promptQuestion: promptQuestion ?? this.promptQuestion,
        promptAnswer: promptAnswer ?? this.promptAnswer,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  factory PromptInfo.fromJson(Map<String, dynamic> json) => PromptInfo(
        id: json["\u0024id"],
        topic: json["topic"],
        type: json["type"],
        promptQuestion: json["prompt_question"],
        promptAnswer: json["prompt_answer"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "topic": topic,
        "type": type,
        "prompt_question": promptQuestion,
        "prompt_answer": promptAnswer,
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}
