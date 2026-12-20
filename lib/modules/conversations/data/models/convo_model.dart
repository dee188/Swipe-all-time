// lib/models/conversation.dart
class Conversation {
  final String id;
  final List<String> userIds;
  final String? senderId;
  final String? lastMessagePreview;
  final int createdAt;
  final int? lastMessageAt;

  Conversation({
    required this.id,
    required this.userIds,
    this.senderId,
    this.lastMessagePreview,
    required this.createdAt,
    this.lastMessageAt,
  });

  factory Conversation.fromMap(Map<String, dynamic> m) => Conversation(
        id: m['\$id'] as String,
        userIds: (m['userIds'] as List?)?.cast<String>() ?? const [],
        senderId: m['senderId'] as String?,
        lastMessagePreview: m['lastMessagePreview'] as String?,
        createdAt: (m['createdAt'] ?? m['\$createdAt']) is int
            ? m['createdAt'] as int
            : DateTime.parse(m['\$createdAt']).millisecondsSinceEpoch,
        lastMessageAt: m['lastMessageAt'] as int?,
      );

  Map<String, dynamic> toMap() => {
        'userIds': userIds,
        'senderId': senderId,
        'lastMessagePreview': lastMessagePreview,
        'createdAt': createdAt,
        'lastMessageAt': lastMessageAt,
      };
}
