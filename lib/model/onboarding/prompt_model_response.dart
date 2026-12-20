import 'dart:convert';

class PromptModelResponse {
  final int? statusCode;
  final bool? success;
  final List<PromptDocument>? documents;
  final int? total;
  final String? nextCursor;

  PromptModelResponse({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  PromptModelResponse copyWith({
    int? statusCode,
    bool? success,
    List<PromptDocument>? documents,
    int? total,
    String? nextCursor,
  }) =>
      PromptModelResponse(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory PromptModelResponse.fromRawJson(String str) =>
      PromptModelResponse.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PromptModelResponse.fromJson(Map<String, dynamic> json) =>
      PromptModelResponse(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<PromptDocument>.from(
                json["documents"].map((x) => PromptDocument.fromJson(x))),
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

class PromptDocument {
  final String? id;
  final String? userId;
  final String? section;
  final String? promptQuestion;
  final String? promptAnswer;

  PromptDocument({
    this.id,
    this.userId,
    this.section,
    this.promptQuestion,
    this.promptAnswer,
  });

  PromptDocument copyWith({
    String? id,
    String? userId,
    String? section,
    String? promptQuestion,
    String? promptAnswer,
  }) =>
      PromptDocument(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        section: section ?? this.section,
        promptQuestion: promptQuestion ?? this.promptQuestion,
        promptAnswer: promptAnswer ?? this.promptAnswer,
      );

  factory PromptDocument.fromRawJson(String str) =>
      PromptDocument.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PromptDocument.fromJson(Map<String, dynamic> json) => PromptDocument(
        id: json["\$id"],
        userId: json["userId"],
        section: json["section"],
        promptQuestion: json["promptQuestion"],
        promptAnswer: json["promptAnswer"],
      );

  Map<String, dynamic> toJson() => {
        "\$id": id,
        "userId": userId,
        "section": section,
        "promptQuestion": promptQuestion,
        "promptAnswer": promptAnswer,
      };
}
