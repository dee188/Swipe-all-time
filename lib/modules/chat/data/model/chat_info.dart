class ChatInfo {
  final String id; // $id from Appwrite
  final String conversationId;
  final String senderId;
  final String kind; // text, audio, image, file, etc.
  final String? text;
  final String? attachmentUrl;
  final String? attachmentType;
  final List<String> readBy;
  final DateTime createdAt;
  final SenderInfo sender;

  ChatInfo({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.kind,
    required this.createdAt,
    required this.sender,
    this.text,
    this.attachmentUrl,
    this.attachmentType,
    this.readBy = const [],
  });

  /// Parse from Appwrite document data
  factory ChatInfo.fromJson(Map<String, dynamic> json) {
    return ChatInfo(
      id: json[r'$id'] as String,
      conversationId: json['conversationId'] as String,
      senderId: json['senderId'] as String,
      kind: json['kind']?.toString() ?? 'text',
      text: json['text'] as String?,
      attachmentUrl: json['attachmentUrl'] as String?,
      attachmentType: json['attachmentType'] as String?,
      readBy: List<String>.from(json['readBy'] ?? []),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        (json['createdAt'] as int) < 1000000000000
            ? (json['createdAt'] as int) * 1000
            : json['createdAt'] as int,
      ),
      sender: SenderInfo.fromJson(json['sender'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      r'$id': id,
      'conversationId': conversationId,
      'senderId': senderId,
      'kind': kind,
      'text': text,
      'attachmentUrl': attachmentUrl,
      'attachmentType': attachmentType,
      'readBy': readBy,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'sender': sender.toJson(),
    };
  }
}

class SenderInfo {
  final String id;
  final String username;
  final String? avatarUrl;

  SenderInfo({
    required this.id,
    required this.username,
    this.avatarUrl,
  });

  factory SenderInfo.fromJson(Map<String, dynamic> json) {
    return SenderInfo(
      id: json['id']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      avatarUrl: json['avatarUrl']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'avatarUrl': avatarUrl,
    };
  }
}
