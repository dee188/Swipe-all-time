import 'dart:convert';

class MessagesModel {
  final int? statusCode;
  final bool? success;
  final List<Message>? messages;

  MessagesModel({
    this.statusCode,
    this.success,
    this.messages,
  });

  MessagesModel copyWith({
    int? statusCode,
    bool? success,
    List<Message>? messages,
  }) =>
      MessagesModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        messages: messages ?? this.messages,
      );

  factory MessagesModel.fromRawJson(String str) =>
      MessagesModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MessagesModel.fromJson(Map<String, dynamic> json) => MessagesModel(
        statusCode: json["statusCode"],
        success: json["success"],
        messages: json["messages"] == null
            ? []
            : List<Message>.from(
                (json["messages"] as List).map((x) => Message.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "messages": messages == null
            ? []
            : List<dynamic>.from(messages!.map((x) => x.toJson())),
      };
}

class Message {
  final String? id;
  final String? conversationId;
  final String? senderId;
  final String? text;
  final int? createdAt;
  final List<String>? readBy; // ✅ new field

  Message({
    this.id,
    this.conversationId,
    this.senderId,
    this.text,
    this.createdAt,
    this.readBy,
  });

  Message copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? text,
    int? createdAt,
    List<String>? readBy,
  }) =>
      Message(
        id: id ?? this.id,
        conversationId: conversationId ?? this.conversationId,
        senderId: senderId ?? this.senderId,
        text: text ?? this.text,
        createdAt: createdAt ?? this.createdAt,
        readBy: readBy ?? this.readBy,
      );

  factory Message.fromRawJson(String str) => Message.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Message.fromJson(Map<String, dynamic> json) => Message(
        id: json["\u0024id"],
        conversationId: json["conversationId"],
        senderId: json["senderId"],
        text: json["text"],
        readBy: json["readBy"] == null
            ? []
            : List<String>.from((json["readBy"] as List).map((x) => x)),
        createdAt: json["createdAt"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "conversationId": conversationId,
        "senderId": senderId,
        "text": text,
        "readBy":
            readBy == null ? [] : List<dynamic>.from(readBy!.map((x) => x)),
        "createdAt": createdAt,
      };
}
