import 'dart:convert';

class ChatInsightModel {
  final int? statusCode;
  final bool? success;
  final Data? data;

  ChatInsightModel({
    this.statusCode,
    this.success,
    this.data,
  });

  ChatInsightModel copyWith({
    int? statusCode,
    bool? success,
    Data? data,
  }) =>
      ChatInsightModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory ChatInsightModel.fromRawJson(String str) =>
      ChatInsightModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ChatInsightModel.fromJson(Map<String, dynamic> json) =>
      ChatInsightModel(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null ? null : Data.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class Data {
  final List<dynamic>? items;
  final Stats? stats;
  final PageInfo? pageInfo;

  Data({
    this.items,
    this.stats,
    this.pageInfo,
  });

  Data copyWith({
    List<dynamic>? items,
    Stats? stats,
    PageInfo? pageInfo,
  }) =>
      Data(
        items: items ?? this.items,
        stats: stats ?? this.stats,
        pageInfo: pageInfo ?? this.pageInfo,
      );

  factory Data.fromRawJson(String str) => Data.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Data.fromJson(Map<String, dynamic> json) => Data(
        items: json["items"] == null
            ? []
            : List<dynamic>.from(json["items"]!.map((x) => x)),
        stats: json["stats"] == null ? null : Stats.fromJson(json["stats"]),
        pageInfo: json["pageInfo"] == null
            ? null
            : PageInfo.fromJson(json["pageInfo"]),
      );

  Map<String, dynamic> toJson() => {
        "items": items == null ? [] : List<dynamic>.from(items!.map((x) => x)),
        "stats": stats?.toJson(),
        "pageInfo": pageInfo?.toJson(),
      };
}

class PageInfo {
  final int? count;

  PageInfo({
    this.count,
  });

  PageInfo copyWith({
    int? count,
  }) =>
      PageInfo(
        count: count ?? this.count,
      );

  factory PageInfo.fromRawJson(String str) =>
      PageInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PageInfo.fromJson(Map<String, dynamic> json) => PageInfo(
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "count": count,
      };
}

class Stats {
  final int? totalMatches;
  final int? withChatCount;
  final int? noChatCount;
  final int? withChatPercentage;
  final int? noChatPercentage;

  Stats({
    this.totalMatches,
    this.withChatCount,
    this.noChatCount,
    this.withChatPercentage,
    this.noChatPercentage,
  });

  Stats copyWith({
    int? totalMatches,
    int? withChatCount,
    int? noChatCount,
    int? withChatPercentage,
    int? noChatPercentage,
  }) =>
      Stats(
        totalMatches: totalMatches ?? this.totalMatches,
        withChatCount: withChatCount ?? this.withChatCount,
        noChatCount: noChatCount ?? this.noChatCount,
        withChatPercentage: withChatPercentage ?? this.withChatPercentage,
        noChatPercentage: noChatPercentage ?? this.noChatPercentage,
      );

  factory Stats.fromRawJson(String str) => Stats.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Stats.fromJson(Map<String, dynamic> json) => Stats(
        totalMatches: json["totalMatches"],
        withChatCount: json["withChatCount"],
        noChatCount: json["noChatCount"],
        withChatPercentage: json["withChatPercentage"],
        noChatPercentage: json["noChatPercentage"],
      );

  Map<String, dynamic> toJson() => {
        "totalMatches": totalMatches,
        "withChatCount": withChatCount,
        "noChatCount": noChatCount,
        "withChatPercentage": withChatPercentage,
        "noChatPercentage": noChatPercentage,
      };
}
