import 'dart:convert';

class EventsModel {
  final int? statusCode;
  final bool? success;
  final List<EventInfo>? documents;
  final int? total;
  final String? nextCursor;

  EventsModel({
    this.statusCode,
    this.success,
    this.documents,
    this.total,
    this.nextCursor,
  });

  EventsModel copyWith({
    int? statusCode,
    bool? success,
    List<EventInfo>? documents,
    int? total,
    String? nextCursor,
  }) =>
      EventsModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        documents: documents ?? this.documents,
        total: total ?? this.total,
        nextCursor: nextCursor ?? this.nextCursor,
      );

  factory EventsModel.fromRawJson(String str) =>
      EventsModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory EventsModel.fromJson(Map<String, dynamic> json) => EventsModel(
        statusCode: json["statusCode"],
        success: json["success"],
        documents: json["documents"] == null
            ? []
            : List<EventInfo>.from(
                json["documents"]!.map((x) => EventInfo.fromJson(x))),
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

class EventInfo {
  final String? id;
  final String? userId;
  final String? title;
  final String? description;
  final String? image;
  final String? type;
  final String? amount;
  final String? currency;
  final List<double>? geoLocation;
  final String? address;
  final String? city;
  final String? country;
  final String? postalCode;
  final DateTime? date;
  final String? time;
  final int? duration;
  final int? maxParticipant;
  final String? requiredItems;
  final int? participantsCount;
  final EventUser? user;

  EventInfo({
    this.id,
    this.userId,
    this.title,
    this.description,
    this.image,
    this.type,
    this.amount,
    this.currency,
    this.geoLocation,
    this.address,
    this.city,
    this.country,
    this.postalCode,
    this.date,
    this.time,
    this.duration,
    this.maxParticipant,
    this.requiredItems,
    this.participantsCount,
    this.user,
  });

  EventInfo copyWith({
    String? id,
    String? userId,
    String? title,
    String? description,
    String? image,
    String? type,
    String? amount,
    String? currency,
    List<double>? geoLocation,
    String? address,
    String? city,
    String? country,
    String? postalCode,
    DateTime? date,
    String? time,
    int? duration,
    int? maxParticipant,
    String? requiredItems,
    int? participantsCount,
    EventUser? user,
  }) =>
      EventInfo(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        title: title ?? this.title,
        description: description ?? this.description,
        image: image ?? this.image,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        geoLocation: geoLocation ?? this.geoLocation,
        address: address ?? this.address,
        city: city ?? this.city,
        country: country ?? this.country,
        postalCode: postalCode ?? this.postalCode,
        date: date ?? this.date,
        time: time ?? this.time,
        duration: duration ?? this.duration,
        maxParticipant: maxParticipant ?? this.maxParticipant,
        requiredItems: requiredItems ?? this.requiredItems,
        participantsCount: participantsCount ?? this.participantsCount,
        user: user ?? this.user,
      );

  factory EventInfo.fromRawJson(String str) =>
      EventInfo.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory EventInfo.fromJson(Map<String, dynamic> json) => EventInfo(
        id: json["\u0024id"],
        userId: json["userId"],
        title: json["title"],
        description: json["description"],
        image: json["image"],
        type: json["type"],
        amount: json["amount"],
        currency: json["currency"],
        geoLocation: json["geoLocation"] == null
            ? []
            : List<double>.from(json["geoLocation"].map((x) => x.toDouble())),
        address: json["address"],
        city: json["city"],
        country: json["country"],
        postalCode: json["postalCode"],
        date: json["date"] != null ? DateTime.tryParse(json["date"]) : null,
        time: json["time"],
        duration: json["duration"],
        maxParticipant: json["maxParticipant"],
        requiredItems: json["requiredItems"],
        participantsCount: json["participantsCount"],
        user: json["user"] != null ? EventUser.fromJson(json["user"]) : null,
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "userId": userId,
        "title": title,
        "description": description,
        "image": image,
        "type": type,
        "amount": amount,
        "currency": currency,
        "geoLocation": geoLocation ?? [],
        "address": address,
        "city": city,
        "country": country,
        "postalCode": postalCode,
        "date": date != null
            ? "${date!.year.toString().padLeft(4, '0')}-${date!.month.toString().padLeft(2, '0')}-${date!.day.toString().padLeft(2, '0')}"
            : null,
        "time": time,
        "duration": duration,
        "maxParticipant": maxParticipant,
        "requiredItems": requiredItems,
        "participantsCount": participantsCount,
        "user": user?.toJson(),
      };
}

class EventUser {
  final String? id;
  final String? name;
  final String? profileImg;

  EventUser({
    this.id,
    this.name,
    this.profileImg,
  });

  factory EventUser.fromJson(Map<String, dynamic> json) => EventUser(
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
