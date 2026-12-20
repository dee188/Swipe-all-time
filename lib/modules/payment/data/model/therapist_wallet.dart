import 'dart:convert';

class TherapistWalletRes {
  final int? statusCode;
  final bool? success;
  final WalletData? data;

  TherapistWalletRes({
    this.statusCode,
    this.success,
    this.data,
  });

  TherapistWalletRes copyWith({
    int? statusCode,
    bool? success,
    WalletData? data,
  }) =>
      TherapistWalletRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        data: data ?? this.data,
      );

  factory TherapistWalletRes.fromRawJson(String str) =>
      TherapistWalletRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistWalletRes.fromJson(Map<String, dynamic> json) =>
      TherapistWalletRes(
        statusCode: json["statusCode"],
        success: json["success"],
        data: json["data"] == null ? null : WalletData.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "data": data?.toJson(),
      };
}

class WalletData {
  final int? currentBalance;
  final String? currency;
  final List<History>? history;
  final bool? hasMore;
  final String? nextCursor;

  WalletData({
    this.currentBalance,
    this.currency,
    this.history,
    this.hasMore,
    this.nextCursor,
  });

  WalletData copyWith({
    int? currentBalance,
    String? currency,
    List<History>? history,
    bool? hasMore,
    String? nextCursor,
  }) =>
      WalletData(
        currentBalance: currentBalance ?? this.currentBalance,
        currency: currency ?? this.currency,
        history: history ?? this.history,
        hasMore: hasMore ?? this.hasMore,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory WalletData.fromRawJson(String str) =>
      WalletData.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory WalletData.fromJson(Map<String, dynamic> json) => WalletData(
        currentBalance:
            json.containsKey("currentBalance") ? json["currentBalance"] : null,
        currency: json["currency"],
        history: json["history"] == null
            ? []
            : List<History>.from(
                json["history"].map((x) => History.fromJson(x)),
              ),
        hasMore: json["hasMore"],
        nextCursor: json["nextCursor"],
      );

  Map<String, dynamic> toJson() => {
        "currentBalance": currentBalance,
        "currency": currency,
        "history": history == null
            ? []
            : List<dynamic>.from(history!.map((x) => x.toJson())),
        "hasMore": hasMore,
        "nextCursor": nextCursor,
      };
}

class History {
  final String? id;
  final String? type;
  final int? amount;
  final String? currency;
  final String? source;
  final String? referenceId;
  final DateTime? createdAt;

  History({
    this.id,
    this.type,
    this.amount,
    this.currency,
    this.source,
    this.referenceId,
    this.createdAt,
  });

  History copyWith({
    String? id,
    String? type,
    int? amount,
    String? currency,
    String? source,
    String? referenceId,
    DateTime? createdAt,
  }) =>
      History(
        id: id ?? this.id,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        source: source ?? this.source,
        referenceId: referenceId ?? this.referenceId,
        createdAt: createdAt ?? this.createdAt,
      );

  factory History.fromRawJson(String str) => History.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory History.fromJson(Map<String, dynamic> json) => History(
        id: json["\u0024id"],
        type: json["type"],
        amount: json["amount"],
        currency: json["currency"],
        source: json["source"],
        referenceId: json["referenceId"],
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "type": type,
        "amount": amount,
        "currency": currency,
        "source": source,
        "referenceId": referenceId,
        "\u0024createdAt": createdAt?.toIso8601String(),
      };
}
