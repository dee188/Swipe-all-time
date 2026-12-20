// lib/models/presence.dart
class Presence {
  final String id; // we'll use `${conversationId}_${userId}`
  final String userId;
  final String conversationId;
  final int lastSeen;
  final int expiresAt;

  Presence({
    required this.id,
    required this.userId,
    required this.conversationId,
    required this.lastSeen,
    required this.expiresAt,
  });

  factory Presence.fromMap(Map<String, dynamic> m) => Presence(
        id: m['\$id'] as String,
        userId: m['userId'] as String,
        conversationId: m['conversationId'] as String,
        lastSeen: m['lastSeen'] as int,
        expiresAt: m['expiresAt'] as int,
      );

  Map<String, dynamic> toMap() => {
        'userId': userId,
        'conversationId': conversationId,
        'lastSeen': lastSeen,
        'expiresAt': expiresAt,
      };

  bool get isOnline => expiresAt > DateTime.now().millisecondsSinceEpoch;
}
