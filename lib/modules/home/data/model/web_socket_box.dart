import 'dart:convert';

SocketEvents socketEventsFromJson(String str) =>
    SocketEvents.fromJson(json.decode(str));

String socketEventsToJson(SocketEvents data) => json.encode(data.toJson());

class SocketEvents {
  final String? type;
  final WebSocketData? data;

  SocketEvents({
    this.type,
    this.data,
  });

  factory SocketEvents.fromJson(Map<String, dynamic> json) => SocketEvents(
        type: json["type"],
        data:
            json["data"] == null ? null : WebSocketData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "type": type,
        "data": data?.toJson(),
      };
}

class WebSocketData {
  final List<String>? events;
  final List<String>? channels;
  final DateTime? timestamp;
  final Payload? payload;

  WebSocketData({
    this.events,
    this.channels,
    this.timestamp,
    this.payload,
  });

  factory WebSocketData.fromJson(Map<String, dynamic> json) => WebSocketData(
        events: json["events"] == null
            ? []
            : List<String>.from(json["events"]!.map((x) => x)),
        channels: json["channels"] == null
            ? []
            : List<String>.from(json["channels"]!.map((x) => x)),
        timestamp: json["timestamp"] == null
            ? null
            : DateTime.parse(json["timestamp"]),
        payload:
            json["payload"] == null ? null : Payload.fromJson(json["payload"]),
      );

  Map<String, dynamic> toJson() => {
        "events":
            events == null ? [] : List<dynamic>.from(events!.map((x) => x)),
        "channels":
            channels == null ? [] : List<dynamic>.from(channels!.map((x) => x)),
        "timestamp": timestamp?.toIso8601String(),
        "payload": payload?.toJson(),
      };
}

class Payload {
  final String? message;
  final String? senderId;
  final String? receiverId;
  final dynamic imageId;
  final dynamic audioId;
  final DateTime? timestamp;
  final bool? isSeenByReceiver;
  final bool? isViewOnce;
  final List<String>? userData;
  final String? id;
  final List<dynamic>? permissions;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic payloadUpdatedAt;
  final String? databaseId;
  final String? collectionId;

  Payload({
    this.message,
    this.senderId,
    this.receiverId,
    this.imageId,
    this.audioId,
    this.timestamp,
    this.isSeenByReceiver,
    this.isViewOnce,
    this.userData,
    this.id,
    this.permissions,
    this.createdAt,
    this.updatedAt,
    this.payloadUpdatedAt,
    this.databaseId,
    this.collectionId,
  });

  factory Payload.fromJson(Map<String, dynamic> json) => Payload(
        message: json["message"],
        senderId: json["senderId"],
        receiverId: json["receiverId"],
        imageId: json["imageId"],
        audioId: json["audioId"],
        timestamp: json["timestamp"] == null
            ? null
            : DateTime.parse(json["timestamp"]),
        isSeenByReceiver: json["isSeenByReceiver"],
        isViewOnce: json["isViewOnce"],
        userData: json["userData"] == null
            ? []
            : List<String>.from(json["userData"]!.map((x) => x)),
        id: json["\u0024id"],
        permissions: json["\u0024permissions"] == null
            ? []
            : List<dynamic>.from(json["\u0024permissions"]!.map((x) => x)),
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
        payloadUpdatedAt: json["updatedAt"],
        databaseId: json["\u0024databaseId"],
        collectionId: json["\u0024collectionId"],
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "senderId": senderId,
        "receiverId": receiverId,
        "imageId": imageId,
        "audioId": audioId,
        "timestamp": timestamp?.toIso8601String(),
        "isSeenByReceiver": isSeenByReceiver,
        "isViewOnce": isViewOnce,
        "userData":
            userData == null ? [] : List<dynamic>.from(userData!.map((x) => x)),
        "\u0024id": id,
        "\u0024permissions": permissions == null
            ? []
            : List<dynamic>.from(permissions!.map((x) => x)),
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
        "updatedAt": payloadUpdatedAt,
        "\u0024databaseId": databaseId,
        "\u0024collectionId": collectionId,
      };
}
