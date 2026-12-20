import 'dart:convert';

class PlansModelRes {
  final int? statusCode;
  final bool? success;
  final List<PlansData>? data;

  PlansModelRes({
    this.statusCode,
    this.success,
    this.data,
  });

  PlansModelRes copyWith({
    int? statusCode,
    bool? success,
    List<PlansData>? data,
  }) =>
      PlansModelRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory PlansModelRes.fromRawJson(String str) =>
      PlansModelRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PlansModelRes.fromJson(Map<String, dynamic> json) => PlansModelRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null
            ? []
            : List<PlansData>.from(
                json["data"]!.map((x) => PlansData.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class PlansData {
  final String? id;
  final String? duration;
  final String? price;
  final bool? recommended;
  final List<String>? features;

  PlansData({
    this.id,
    this.duration,
    this.price,
    this.recommended,
    this.features,
  });

  PlansData copyWith({
    String? id,
    String? duration,
    String? price,
    bool? recommended,
    List<String>? features,
  }) =>
      PlansData(
        id: id ?? this.id,
        duration: duration ?? this.duration,
        price: price ?? this.price,
        recommended: recommended ?? this.recommended,
        features: features ?? this.features,
      );

  factory PlansData.fromRawJson(String str) =>
      PlansData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory PlansData.fromJson(Map<String, dynamic> json) => PlansData(
        id: json["\u0024id"],
        duration: json["duration"],
        price: json["price"],
        recommended: json["recommended"],
        features: json["features"] == null
            ? []
            : List<String>.from(json["features"]!.map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "duration": duration,
        "price": price,
        "recommended": recommended,
        "features":
            features == null ? [] : List<dynamic>.from(features!.map((x) => x)),
      };
}
