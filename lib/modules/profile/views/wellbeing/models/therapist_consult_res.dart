import 'dart:convert';

class TherapistConsulRes {
  final int? statusCode;
  final bool? success;
  final List<Consultation>? documents;
  final int? total;
  final String? nextCursor;

  TherapistConsulRes({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  TherapistConsulRes copyWith({
    int? statusCode,
    bool? success,
    List<Consultation>? documents,
    int? total,
    String? nextCursor,
  }) =>
      TherapistConsulRes(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory TherapistConsulRes.fromRawJson(String str) =>
      TherapistConsulRes.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory TherapistConsulRes.fromJson(Map<String, dynamic> json) =>
      TherapistConsulRes(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<Consultation>.from(
                json["documents"]!.map((x) => Consultation.fromJson(x))),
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

class Consultation {
  final String? id;
  final String? therapistId;
  final String? userId;
  final String? offerId;
  final DateTime? startAt;
  final DateTime? endAt;
  final String? timezone;
  final String? mode;
  final int? priceCents;
  final String? currency;
  final String? status;
  final String? paymentStatus;
  final dynamic paymentRef;
  final dynamic notes;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final OfferDetails? offerDetails;
  final UserDetails? userDetails;

  Consultation({
    this.id,
    this.therapistId,
    this.userId,
    this.offerId,
    this.startAt,
    this.endAt,
    this.timezone,
    this.mode,
    this.priceCents,
    this.currency,
    this.status,
    this.paymentStatus,
    this.paymentRef,
    this.notes,
    this.createdAt,
    this.updatedAt,
    this.offerDetails,
    this.userDetails,
  });

  Consultation copyWith({
    String? id,
    String? therapistId,
    String? userId,
    String? offerId,
    DateTime? startAt,
    DateTime? endAt,
    String? timezone,
    String? mode,
    int? priceCents,
    String? currency,
    String? status,
    String? paymentStatus,
    dynamic paymentRef,
    dynamic notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    OfferDetails? offerDetails,
    UserDetails? userDetails,
  }) =>
      Consultation(
        id: id ?? this.id,
        therapistId: therapistId ?? this.therapistId,
        userId: userId ?? this.userId,
        offerId: offerId ?? this.offerId,
        startAt: startAt ?? this.startAt,
        endAt: endAt ?? this.endAt,
        timezone: timezone ?? this.timezone,
        mode: mode ?? this.mode,
        priceCents: priceCents ?? this.priceCents,
        currency: currency ?? this.currency,
        status: status ?? this.status,
        paymentStatus: paymentStatus ?? this.paymentStatus,
        paymentRef: paymentRef ?? this.paymentRef,
        notes: notes ?? this.notes,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        offerDetails: offerDetails ?? this.offerDetails,
        userDetails: userDetails ?? this.userDetails,
      );

  factory Consultation.fromRawJson(String str) =>
      Consultation.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory Consultation.fromJson(Map<String, dynamic> json) => Consultation(
        id: json["\u0024id"],
        therapistId: json["therapistId"],
        userId: json["userId"],
        offerId: json["offerId"],
        startAt:
            json["startAt"] == null ? null : DateTime.parse(json["startAt"]),
        endAt: json["endAt"] == null ? null : DateTime.parse(json["endAt"]),
        timezone: json["timezone"],
        mode: json["mode"],
        priceCents: json["priceCents"],
        currency: json["currency"],
        status: json["status"],
        paymentStatus: json["paymentStatus"],
        paymentRef: json["paymentRef"],
        notes: json["notes"],
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
        offerDetails: json["offerDetails"] == null
            ? null
            : OfferDetails.fromJson(json["offerDetails"]),
        userDetails: json["userDetails"] == null
            ? null
            : UserDetails.fromJson(json["userDetails"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "therapistId": therapistId,
        "userId": userId,
        "offerId": offerId,
        "startAt": startAt?.toIso8601String(),
        "endAt": endAt?.toIso8601String(),
        "timezone": timezone,
        "mode": mode,
        "priceCents": priceCents,
        "currency": currency,
        "status": status,
        "paymentStatus": paymentStatus,
        "paymentRef": paymentRef,
        "notes": notes,
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
        "offerDetails": offerDetails?.toJson(),
        "userDetails": userDetails?.toJson(),
      };
}

class OfferDetails {
  final String? offerId;
  final int? durationMinutes;
  final String? priceCents;
  final String? currency;
  final String? description;

  OfferDetails({
    this.offerId,
    this.durationMinutes,
    this.priceCents,
    this.currency,
    this.description,
  });

  OfferDetails copyWith({
    String? offerId,
    int? durationMinutes,
    String? priceCents,
    String? currency,
    String? description,
  }) =>
      OfferDetails(
        offerId: offerId ?? this.offerId,
        durationMinutes: durationMinutes ?? this.durationMinutes,
        priceCents: priceCents ?? this.priceCents,
        currency: currency ?? this.currency,
        description: description ?? this.description,
      );

  factory OfferDetails.fromRawJson(String str) =>
      OfferDetails.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory OfferDetails.fromJson(Map<String, dynamic> json) => OfferDetails(
        offerId: json["offerId"],
        durationMinutes: json["durationMinutes"],
        priceCents: json["priceCents"],
        currency: json["currency"],
        description: json["description"],
      );

  Map<String, dynamic> toJson() => {
        "offerId": offerId,
        "durationMinutes": durationMinutes,
        "priceCents": priceCents,
        "currency": currency,
        "description": description,
      };
}

class UserDetails {
  final String? id;
  final String? name;
  final String? profileImg;

  UserDetails({
    this.id,
    this.name,
    this.profileImg,
  });

  UserDetails copyWith({
    String? id,
    String? name,
    String? profileImg,
  }) =>
      UserDetails(
        id: id ?? this.id,
        name: name ?? this.name,
        profileImg: profileImg ?? this.profileImg,
      );

  factory UserDetails.fromRawJson(String str) =>
      UserDetails.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory UserDetails.fromJson(Map<String, dynamic> json) => UserDetails(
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
