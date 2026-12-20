import 'dart:convert';

class SelfHelpRes {
  final int? statusCode;
  final bool? success;
  final List<SelfHelpData>? documents;
  final int? total;
  final String? nextCursor;

  SelfHelpRes({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  SelfHelpRes copyWith({
    int? statusCode,
    bool? success,
    List<SelfHelpData>? documents,
    int? total,
    String? nextCursor,
  }) =>
      SelfHelpRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory SelfHelpRes.fromRawJson(String str) =>
      SelfHelpRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SelfHelpRes.fromJson(Map<String, dynamic> json) => SelfHelpRes(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<SelfHelpData>.from(
                json["documents"]!.map((x) => SelfHelpData.fromJson(x))),
        total: json["total"],
        nextCursor: json["nextCursor"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "documents": documents == null
            ? []
            : List<dynamic>.from(documents!.map((x) => x.toJson())),
        "total": total,
        "nextCursor": nextCursor,
      };
}

class SelfHelpData {
  final String? title;
  final String? authorId;
  final bool? published;
  final int? publishedAt;
  final List<String>? tags;
  final String? contentType;
  final String? content;
  final List<String>? imageIds;
  final DateTime? updatedAt;
  final List<String>? imageUrls;
  final SelfHelpAuthor? author;

  SelfHelpData({
    this.title,
    this.authorId,
    this.published,
    this.publishedAt,
    this.tags,
    this.contentType,
    this.content,
    this.imageIds,
    this.updatedAt,
    this.imageUrls,
    this.author,
  });

  SelfHelpData copyWith({
    String? title,
    String? authorId,
    bool? published,
    int? publishedAt,
    List<String>? tags,
    String? contentType,
    String? content,
    List<String>? imageIds,
    DateTime? updatedAt,
    List<String>? imageUrls,
    SelfHelpAuthor? author,
  }) =>
      SelfHelpData(
        title: title ?? this.title,
        authorId: authorId ?? this.authorId,
        published: published ?? this.published,
        publishedAt: publishedAt ?? this.publishedAt,
        tags: tags ?? this.tags,
        contentType: contentType ?? this.contentType,
        content: content ?? this.content,
        imageIds: imageIds ?? this.imageIds,
        updatedAt: updatedAt ?? this.updatedAt,
        imageUrls: imageUrls ?? this.imageUrls,
        author: author ?? this.author,
      );

  factory SelfHelpData.fromRawJson(String str) =>
      SelfHelpData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SelfHelpData.fromJson(Map<String, dynamic> json) => SelfHelpData(
        title: json["title"],
        authorId: json["authorId"],
        published: json["published"],
        publishedAt: json["publishedAt"],
        tags: json["tags"] == null
            ? []
            : List<String>.from(json["tags"]!.map((x) => x)),
        contentType: json["contentType"],
        content: json["content"],
        imageIds: json["imageIds"] == null
            ? []
            : List<String>.from(json["imageIds"]!.map((x) => x)),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
        imageUrls: json["imageUrls"] == null
            ? []
            : List<String>.from(json["imageUrls"]!.map((x) => x)),
        author: json["author"] == null
            ? null
            : SelfHelpAuthor.fromJson(json["author"]),
      );

  Map<String, dynamic> toJson() => {
        "title": title,
        "authorId": authorId,
        "published": published,
        "publishedAt": publishedAt,
        "tags": tags == null ? [] : List<dynamic>.from(tags!.map((x) => x)),
        "contentType": contentType,
        "content": content,
        "imageIds":
            imageIds == null ? [] : List<dynamic>.from(imageIds!.map((x) => x)),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
        "imageUrls": imageUrls == null
            ? []
            : List<dynamic>.from(imageUrls!.map((x) => x)),
        "author": author?.toJson(),
      };
}

class SelfHelpAuthor {
  final String? id;
  final String? name;
  final String? profileImg;

  SelfHelpAuthor({
    this.id,
    this.name,
    this.profileImg,
  });

  SelfHelpAuthor copyWith({
    String? id,
    String? name,
    String? profileImg,
  }) =>
      SelfHelpAuthor(
        id: id ?? this.id,
        name: name ?? this.name,
        profileImg: profileImg ?? this.profileImg,
      );

  factory SelfHelpAuthor.fromRawJson(String str) =>
      SelfHelpAuthor.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory SelfHelpAuthor.fromJson(Map<String, dynamic> json) => SelfHelpAuthor(
        id: json["\u0024id"],
        name: json["name"],
        profileImg: json["profileImg"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "name": name,
        "profileImg": profileImg,
      };
}
