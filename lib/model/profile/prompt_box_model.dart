class PromptBoxModel {
  final String section;
  final String promptQuestion;
  final String? promptAnswer;
  final String? userId;
  final String? promptId;

  PromptBoxModel({
    required this.section,
    required this.promptQuestion,
    this.promptAnswer,
    this.userId,
    this.promptId,
  });

  PromptBoxModel copyWith({
    String? newTopic,
    String? newQuestion,
    String? newAnswer,
    String? newUserId,
    String? newPromptId,
  }) {
    return PromptBoxModel(
      section: newTopic ?? section,
      promptQuestion: newQuestion ?? promptQuestion,
      promptAnswer: newAnswer ?? promptAnswer,
      userId: newUserId ?? userId,
      promptId: newPromptId ?? promptId,
    );
  }

  factory PromptBoxModel.fromJson(Map<String, dynamic> json) {
    return PromptBoxModel(
      section: json['section'] ?? '',
      promptQuestion: json['promptQuestion'] ?? '',
      promptAnswer: json['promptAnswer'],
      userId: json['userId'],
      promptId: json['promptId'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (userId != null) 'userId': userId,
      if (promptId != null) 'promptId': promptId,
      'section': section,
      'promptQuestion': promptQuestion,
      'promptAnswer': promptAnswer,
    };
  }
}
