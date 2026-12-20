// lib/models/chat_message.dart
class ChatMessage {
  final String id;
  final String conversationId;
  final String? senderId; // <-- nullable
  final String? text;
  final String? kind;
  final int createdAt;

  ChatMessage({
    required this.id,
    required this.conversationId,
    required this.createdAt,
    this.senderId,
    this.text,
    this.kind,
  });

  factory ChatMessage.fromMap(Map<String, dynamic> m) {
    // id & conversationId should exist; coerce to String just in case
    final id = (m[r'$id'] ?? '').toString();
    final convoId = (m['conversationId'] ?? '').toString();

    // senderId can be null for system messages, etc.
    final String? senderId = m.containsKey('senderId') && m['senderId'] != null
        ? m['senderId'].toString()
        : null;

    // createdAt: prefer your int field; otherwise parse Appwrite $createdAt ISO
    int createdAt;
    final rawCreatedAt = m['createdAt'];
    if (rawCreatedAt is int) {
      createdAt = rawCreatedAt;
    } else if (m[r'$createdAt'] is String) {
      createdAt = DateTime.parse(m[r'$createdAt']).millisecondsSinceEpoch;
    } else if (rawCreatedAt is String) {
      // In case someone stored a stringified int
      createdAt =
          int.tryParse(rawCreatedAt) ?? DateTime.now().millisecondsSinceEpoch;
    } else {
      createdAt = DateTime.now().millisecondsSinceEpoch;
    }

    return ChatMessage(
      id: id,
      conversationId: convoId,
      senderId: senderId,
      text: m['text'] as String?,
      kind: m['kind'] as String?,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'conversationId': conversationId,
        'senderId': senderId,
        'text': text,
        'kind': kind,
        'createdAt': createdAt,
      };
}
