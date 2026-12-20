import 'dart:convert';

class ConversationModel {
  final int? statusCode;
  final bool? success;
  final ConversationData? data;

  ConversationModel({this.statusCode, this.success, this.data});

  ConversationModel copyWith({
    int? statusCode,
    bool? success,
    ConversationData? data,
  }) =>
      ConversationModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory ConversationModel.fromRawJson(String str) =>
      ConversationModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ConversationModel.fromJson(Map<String, dynamic> json) =>
      ConversationModel(
        statusCode: json['statusCode'],
        success: json['success'],
        data: json['data'] == null
            ? null
            : ConversationData.fromJson(json['data']),
      );

  Map<String, dynamic> toJson() => {
        'statusCode': statusCode,
        'success': success,
        'data': data?.toJson(),
      };
}

class ConversationData {
  final List<ConversationItem>? items;
  final PageInfo? pageInfo;

  ConversationData({this.items, this.pageInfo});

  ConversationData copyWith({
    List<ConversationItem>? items,
    PageInfo? pageInfo,
  }) =>
      ConversationData(
        items: items ?? this.items,
        pageInfo: pageInfo ?? this.pageInfo,
      );

  factory ConversationData.fromRawJson(String str) =>
      ConversationData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ConversationData.fromJson(Map<String, dynamic> json) =>
      ConversationData(
        items: json['items'] == null
            ? []
            : List<ConversationItem>.from((json['items'] as List)
                .map((x) => ConversationItem.fromJson(x))),
        pageInfo: json['pageInfo'] == null
            ? null
            : PageInfo.fromJson(json['pageInfo']),
      );

  Map<String, dynamic> toJson() => {
        'items': items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        'pageInfo': pageInfo?.toJson(),
      };
}

class ConversationItem {
  final String? conversationId;
  final List<String>? userIds;
  final int? createdAt;
  final int? lastMessageAt;
  final String? lastMessagePreview;
  final List<SenderInfo>? sender;

  ConversationItem({
    this.conversationId,
    this.userIds,
    this.createdAt,
    this.lastMessageAt,
    this.lastMessagePreview,
    this.sender,
  });

  ConversationItem copyWith({
    String? conversationId,
    List<String>? userIds,
    int? createdAt,
    int? lastMessageAt,
    String? lastMessagePreview,
    List<SenderInfo>? sender,
  }) =>
      ConversationItem(
        conversationId: conversationId ?? this.conversationId,
        userIds: userIds ?? this.userIds,
        createdAt: createdAt ?? this.createdAt,
        lastMessageAt: lastMessageAt ?? this.lastMessageAt,
        lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
        sender: sender ?? this.sender,
      );

  factory ConversationItem.fromRawJson(String str) =>
      ConversationItem.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ConversationItem.fromJson(Map<String, dynamic> json) =>
      ConversationItem(
        conversationId: json['conversationId'],
        userIds: json['userIds'] == null
            ? []
            : List<String>.from(
                (json['userIds'] as List).map((x) => x.toString())),
        createdAt: json['createdAt'],
        lastMessageAt: json['lastMessageAt'],
        lastMessagePreview: json['lastMessagePreview'],
        sender: json['sender'] == null
            ? []
            : json['sender'] is List
                ? List<SenderInfo>.from(
                    (json['sender'] as List).map((x) => SenderInfo.fromJson(x)))
                : [SenderInfo.fromJson(json['sender'])],
      );

  Map<String, dynamic> toJson() => {
        'conversationId': conversationId,
        'userIds':
            userIds == null ? [] : List<dynamic>.from(userIds!.map((x) => x)),
        'createdAt': createdAt,
        'lastMessageAt': lastMessageAt,
        'lastMessagePreview': lastMessagePreview,
        'sender': sender == null
            ? []
            : List<dynamic>.from(sender!.map((x) => x.toJson())),
      };
}

class SenderInfo {
  final String? id; // maps from "$id"
  final String? name;
  final String? profileImg;

  SenderInfo({this.id, this.name, this.profileImg});

  SenderInfo copyWith({
    String? id,
    String? name,
    String? profileImg,
  }) =>
      SenderInfo(
        id: id ?? this.id,
        name: name ?? this.name,
        profileImg: profileImg ?? this.profileImg,
      );

  factory SenderInfo.fromJson(Map<String, dynamic> json) => SenderInfo(
        id: json['\$id'],
        name: json['name'],
        profileImg: json['profileImg'],
      );

  Map<String, dynamic> toJson() => {
        '\$id': id,
        'name': name,
        'profileImg': profileImg,
      };
}

class PageInfo {
  final String? cursorNext;
  final int? count;

  PageInfo({this.cursorNext, this.count});

  PageInfo copyWith({
    String? cursorNext,
    int? count,
  }) =>
      PageInfo(
        cursorNext: cursorNext ?? this.cursorNext,
        count: count ?? this.count,
      );

  factory PageInfo.fromRawJson(String str) =>
      PageInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PageInfo.fromJson(Map<String, dynamic> json) => PageInfo(
        cursorNext: json['cursorNext'],
        count: json['count'],
      );

  Map<String, dynamic> toJson() => {
        'cursorNext': cursorNext,
        'count': count,
      };
}
