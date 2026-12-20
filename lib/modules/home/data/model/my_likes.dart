import 'dart:convert';

MyLikes myLikesFromJson(String str) => MyLikes.fromJson(json.decode(str));

String myLikesToJson(MyLikes data) => json.encode(data.toJson());

class MyLikes {
  final List<LikeInfo>? likes;

  MyLikes({
    this.likes,
  });

  factory MyLikes.fromJson(Map<String, dynamic> json) => MyLikes(
        likes: json["likes"] == null
            ? []
            : List<LikeInfo>.from(
                json["likes"]!.map((x) => LikeInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "likes": likes == null
            ? []
            : List<dynamic>.from(likes!.map((x) => x.toJson())),
      };
}

class LikeInfo {
  final String? swiperUserId;
  final String? targetUserId;
  final String? action;
  final double? percentage;
  final int? timestamp;
  final String? id;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<String>? permissions;
  final String? databaseId;
  final String? collectionId;

  LikeInfo({
    this.swiperUserId,
    this.targetUserId,
    this.action,
    this.percentage,
    this.timestamp,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.permissions,
    this.databaseId,
    this.collectionId,
  });

  factory LikeInfo.fromJson(Map<String, dynamic> json) => LikeInfo(
        swiperUserId: json["swiper_user_id"],
        targetUserId: json["target_user_id"],
        action: json["action"],
        percentage: json["percentage"]?.toDouble(),
        timestamp: json["timestamp"],
        id: json["\u0024id"],
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
        permissions: json["\u0024permissions"] == null
            ? []
            : List<String>.from(json["\u0024permissions"]!.map((x) => x)),
        databaseId: json["\u0024databaseId"],
        collectionId: json["\u0024collectionId"],
      );

  Map<String, dynamic> toJson() => {
        "swiper_user_id": swiperUserId,
        "target_user_id": targetUserId,
        "action": action,
        "percentage": percentage,
        "timestamp": timestamp,
        "\u0024id": id,
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
        "\u0024permissions": permissions == null
            ? []
            : List<dynamic>.from(permissions!.map((x) => x)),
        "\u0024databaseId": databaseId,
        "\u0024collectionId": collectionId,
      };
}
