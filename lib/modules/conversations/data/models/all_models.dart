// models/conversation_model.dart
class Conversation {
  final String id;
  final List<String> userIds;
  final String senderId;
  final String? senderName;
  final String? senderImage;
  final String lastMessagePreview;
  final int createdAt;
  final int lastMessageAt;
  final DateTime createdDateTime;
  final DateTime updatedDateTime;

  Conversation({
    required this.id,
    required this.userIds,
    required this.senderId,
    this.senderName,
    this.senderImage,
    required this.lastMessagePreview,
    required this.createdAt,
    required this.lastMessageAt,
    required this.createdDateTime,
    required this.updatedDateTime,
  });

  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['\$id'] ?? json['conversationId'] ?? '',
      userIds: List<String>.from(json['userIds'] ?? []),
      senderId: json['senderId'] ?? '',
      senderName: json['senderName'],
      senderImage: json['senderImage'],
      lastMessagePreview: json['lastMessagePreview'] ?? '',
      createdAt: json['createdAt'] ?? 0,
      lastMessageAt: json['lastMessageAt'] ?? 0,
      createdDateTime:
          DateTime.tryParse(json['\$createdAt'] ?? '') ?? DateTime.now(),
      updatedDateTime:
          DateTime.tryParse(json['\$updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        '\$id': id,
        'userIds': userIds,
        'senderId': senderId,
        'senderName': senderName,
        'senderImage': senderImage,
        'lastMessagePreview': lastMessagePreview,
        'createdAt': createdAt,
        'lastMessageAt': lastMessageAt,
        '\$createdAt': createdDateTime.toIso8601String(),
        '\$updatedAt': updatedDateTime.toIso8601String(),
      };

  Conversation copyWith({
    String? id,
    List<String>? userIds,
    String? senderId,
    String? senderName,
    String? senderImage,
    String? lastMessagePreview,
    int? createdAt,
    int? lastMessageAt,
    DateTime? createdDateTime,
    DateTime? updatedDateTime,
  }) {
    return Conversation(
      id: id ?? this.id,
      userIds: userIds ?? this.userIds,
      senderId: senderId ?? this.senderId,
      senderName: senderName ?? this.senderName,
      senderImage: senderImage ?? this.senderImage,
      lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
      createdAt: createdAt ?? this.createdAt,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      createdDateTime: createdDateTime ?? this.createdDateTime,
      updatedDateTime: updatedDateTime ?? this.updatedDateTime,
    );
  }
}

// models/message_model.dart
class Message {
  final String id;
  final String conversationId;
  final String senderId;
  final String text;
  final String kind; // 'text' or 'system'
  final String? attachmentUrl;
  final String? attachmentType;
  final List<String> readBy;
  final DateTime createdDateTime;
  final DateTime updatedDateTime;

  Message({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.text,
    required this.kind,
    this.attachmentUrl,
    this.attachmentType,
    required this.readBy,
    required this.createdDateTime,
    required this.updatedDateTime,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['\$id'] ?? '',
      conversationId: json['conversationId'] ?? '',
      senderId: json['senderId'] ?? '',
      text: json['text'] ?? '',
      kind: json['kind'] ?? 'text',
      attachmentUrl: json['attachmentUrl'],
      attachmentType: json['attachmentType'],
      readBy: List<String>.from(json['readBy'] ?? []),
      createdDateTime: DateTime.parse(
          json['\$createdAt'] ?? DateTime.now().toIso8601String()),
      updatedDateTime: DateTime.parse(
          json['\$updatedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '\$id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'text': text,
      'kind': kind,
      'attachmentUrl': attachmentUrl,
      'attachmentType': attachmentType,
      'readBy': readBy,
      '\$createdAt': createdDateTime.toIso8601String(),
      '\$updatedAt': updatedDateTime.toIso8601String(),
    };
  }
}
