import 'dart:convert';

class OffersModelRes {
  final int? statusCode;
  final bool? success;
  final List<OffersData>? data;
  final PageInfo? pageInfo;

  OffersModelRes({
    this.statusCode,
    this.success,
    this.data,
    this.pageInfo,
  });

  OffersModelRes copyWith({
    int? statusCode,
    bool? success,
    List<OffersData>? data,
    PageInfo? pageInfo,
  }) =>
      OffersModelRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
        pageInfo: pageInfo ?? this.pageInfo,
      );

  factory OffersModelRes.fromRawJson(String str) =>
      OffersModelRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory OffersModelRes.fromJson(Map<String, dynamic> json) => OffersModelRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<OffersData>.from(
                json["data"]!.map((x) => OffersData.fromJson(x))),
        pageInfo: json["pageInfo"] == null
            ? null
            : PageInfo.fromJson(json["pageInfo"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
        "pageInfo": pageInfo?.toJson(),
      };
}

class OffersData {
  final String? id;
  final String? title;
  final String? therapistId;
  final int? durationMinutes;
  final String? currency;
  final int? priceCents;

  OffersData({
    this.id,
    this.title,
    this.therapistId,
    this.durationMinutes,
    this.currency,
    this.priceCents,
  });

  OffersData copyWith({
    String? id,
    String? title,
    String? therapistId,
    int? durationMinutes,
    String? currency,
    int? priceCents,
  }) =>
      OffersData(
        id: id ?? this.id,
        title: title ?? this.title,
        therapistId: therapistId ?? this.therapistId,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        currency: currency ?? this.currency,
        priceCents: priceCents ?? this.priceCents,
      );

  factory OffersData.fromRawJson(String str) =>
      OffersData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory OffersData.fromJson(Map<String, dynamic> json) => OffersData(
        id: json["\u0024id"],
        title: json["title"],
        therapistId: json["therapistId"],
        durationMinutes: json["durationMinutes"],
        currency: json["currency"],
        priceCents: json["priceCents"] != null
            ? int.tryParse(json["priceCents"].toString())
            : null,
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "title": title,
        "therapistId": therapistId,
        "durationMinutes": durationMinutes,
        "currency": currency,
        "priceCents": priceCents?.toString(),
      };
}

class PageInfo {
  final int? total;
  final bool? hasMore;
  final String? nextCursor;

  PageInfo({
    this.total,
    this.hasMore,
    this.nextCursor,
  });

  PageInfo copyWith({
    int? total,
    bool? hasMore,
    String? nextCursor,
  }) =>
      PageInfo(
        total: total ?? this.total,
        hasMore: hasMore ?? this.hasMore,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory PageInfo.fromRawJson(String str) =>
      PageInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PageInfo.fromJson(Map<String, dynamic> json) => PageInfo(
        total: json["total"],
        hasMore: json["hasMore"],
        nextCursor: json["nextCursor"],
      );

  Map<String, dynamic> toJson() => {
        "total": total,
        "hasMore": hasMore,
        "nextCursor": nextCursor,
      };
}
