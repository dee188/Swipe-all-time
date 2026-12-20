import 'dart:convert';

class MatchResponseModel {
  final int? statusCode;
  final bool? success;
  final MatchData? data;

  MatchResponseModel({
    this.statusCode,
    this.success,
    this.data,
  });

  MatchResponseModel copyWith({
    int? statusCode,
    bool? success,
    MatchData? data,
  }) =>
      MatchResponseModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory MatchResponseModel.fromRawJson(String str) =>
      MatchResponseModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MatchResponseModel.fromJson(Map<String, dynamic> json) =>
      MatchResponseModel(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null ? null : MatchData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class MatchData {
  final List<MatchInfo>? items;
  final PageInfo? pageInfo;

  MatchData({
    this.items,
    this.pageInfo,
  });

  MatchData copyWith({
    List<MatchInfo>? items,
    PageInfo? pageInfo,
  }) =>
      MatchData(
        items: items ?? this.items,
        pageInfo: pageInfo ?? this.pageInfo,
      );

  factory MatchData.fromRawJson(String str) =>
      MatchData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MatchData.fromJson(Map<String, dynamic> json) => MatchData(
        items: json["items"] == null
            ? []
            : List<MatchInfo>.from(
                json["items"]!.map((x) => MatchInfo.fromJson(x))),
        pageInfo: json["pageInfo"] == null
            ? null
            : PageInfo.fromJson(json["pageInfo"]),
      );

  Map<String, dynamic> toJson() => {
        "items": items == null
            ? []
            : List<dynamic>.from(items!.map((x) => x.toJson())),
        "pageInfo": pageInfo?.toJson(),
      };
}

class MatchInfo {
  final String? matchId;
  final int? matchedAt;
  final int? lastMessageAt;
  final String? lastMessagePreview;
  final double? matchPercentage;
  final UserDetail? userDetail;

  MatchInfo({
    this.matchId,
    this.matchedAt,
    this.lastMessageAt,
    this.lastMessagePreview,
    this.matchPercentage,
    this.userDetail,
  });

  MatchInfo copyWith({
    String? matchId,
    int? matchedAt,
    int? lastMessageAt,
    String? lastMessagePreview,
    double? matchPercentage,
    UserDetail? userDetail,
  }) =>
      MatchInfo(
        matchId: matchId ?? this.matchId,
        matchedAt: matchedAt ?? this.matchedAt,
        lastMessageAt: lastMessageAt ?? this.lastMessageAt,
        lastMessagePreview: lastMessagePreview ?? this.lastMessagePreview,
        matchPercentage: matchPercentage ?? this.matchPercentage,
        userDetail: userDetail ?? this.userDetail,
      );

  factory MatchInfo.fromRawJson(String str) =>
      MatchInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MatchInfo.fromJson(Map<String, dynamic> json) => MatchInfo(
        matchId: json["matchId"],
        matchedAt: json["matchedAt"],
        lastMessageAt: json["lastMessageAt"],
        lastMessagePreview: json["lastMessagePreview"],
        matchPercentage: json["matchPercentage"]?.toDouble(),
        userDetail: json["userDetail"] == null
            ? null
            : UserDetail.fromJson(json["userDetail"]),
      );

  Map<String, dynamic> toJson() => {
        "matchId": matchId,
        "matchedAt": matchedAt,
        "lastMessageAt": lastMessageAt,
        "lastMessagePreview": lastMessagePreview,
        "matchPercentage": matchPercentage,
        "userDetail": userDetail?.toJson(),
      };
}

class UserDetail {
  final String? id;
  final String? name;
  final DateTime? dateOfBirth;
  final String? address;
  final String? city;
  final String? country;
  final String? profileImg;
  final String? postalCode;

  UserDetail({
    this.id,
    this.name,
    this.dateOfBirth,
    this.address,
    this.city,
    this.country,
    this.profileImg,
    this.postalCode,
  });

  UserDetail copyWith({
    String? id,
    String? name,
    DateTime? dateOfBirth,
    String? address,
    String? city,
    String? country,
    String? profileImg,
    String? postalCode,
  }) =>
      UserDetail(
        id: id ?? this.id,
        name: name ?? this.name,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        address: address ?? this.address,
        city: city ?? this.city,
        country: country ?? this.country,
        profileImg: profileImg ?? this.profileImg,
        postalCode: postalCode ?? this.postalCode,
      );

  factory UserDetail.fromRawJson(String str) =>
      UserDetail.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserDetail.fromJson(Map<String, dynamic> json) => UserDetail(
        id: json["\u0024id"],
        name: json["name"],
        dateOfBirth: json["dateOfBirth"] == null
            ? null
            : DateTime.parse(json["dateOfBirth"]),
        address: json["address"],
        city: json["city"],
        country: json["country"],
        profileImg: json["profileImg"],
        postalCode: json["postalCode"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "name": name,
        "dateOfBirth":
            "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "address": address,
        "city": city,
        "country": country,
        "profileImg": profileImg,
        "postalCode": postalCode,
      };
}

class PageInfo {
  final String? cursorNext;
  final int? count;

  PageInfo({
    this.cursorNext,
    this.count,
  });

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
        cursorNext: json["cursorNext"],
        count: json["count"],
      );

  Map<String, dynamic> toJson() => {
        "cursorNext": cursorNext,
        "count": count,
      };
}
