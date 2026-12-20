class PresenceModel {
  final String id;
  final String userId;
  final String? conversationId;
  final int lastSeen;
  final int expiresAt;

  PresenceModel({
    required this.id,
    required this.userId,
    this.conversationId,
    required this.lastSeen,
    required this.expiresAt,
  });

  factory PresenceModel.fromJson(Map<String, dynamic> json) {
    return PresenceModel(
      id: json[r'$id'] ?? '',
      userId: json['userId'] ?? '',
      conversationId: json['conversationId'],
      lastSeen: json['lastSeen'] ?? 0,
      expiresAt: json['expiresAt'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'conversationId': conversationId,
        'lastSeen': lastSeen,
        'expiresAt': expiresAt,
      };
}
