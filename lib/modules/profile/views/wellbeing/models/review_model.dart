import 'dart:convert';

class ReviewModelRes {
  final int? statusCode;
  final bool? success;
  final List<dynamic>? documents;
  final int? total;
  final dynamic nextCursor;

  ReviewModelRes({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  ReviewModelRes copyWith({
    int? statusCode,
    bool? success,
    List<dynamic>? documents,
    int? total,
    dynamic nextCursor,
  }) =>
      ReviewModelRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory ReviewModelRes.fromRawJson(String str) =>
      ReviewModelRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory ReviewModelRes.fromJson(Map<String, dynamic> json) => ReviewModelRes(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<dynamic>.from(json["documents"]!.map((x) => x)),
        total: json["total"],
        nextCursor: json["nextCursor"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "documents": documents == null
            ? []
            : List<dynamic>.from(documents!.map((x) => x)),
        "total": total,
        "nextCursor": nextCursor,
      };
}
