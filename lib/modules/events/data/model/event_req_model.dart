// lib/modules/events/data/model/event_request_model.dart
import 'dart:convert';

class EventRequestModel {
  final String? eventId;
  final String? userId;
  final String? title;
  final String? description;
  final String? address;
  final String? date; // YYYY-MM-DD
  final String? time; // HH:mm
  final int? duration;
  final int? maxParticipant;
  final String? type; // Free / Paid
  final String? requiredItems;
  final String? image; // File path or remote URL
  final List<double>? geoLocation;
  final String? city;
  final String? country;
  final String? postalCode;
  final String? amount;
  final String? currency;

  const EventRequestModel({
    this.eventId,
    this.userId,
    this.title,
    this.description,
    this.address,
    this.date,
    this.time,
    this.duration,
    this.maxParticipant,
    this.type,
    this.requiredItems,
    this.image,
    this.geoLocation,
    this.city,
    this.country,
    this.postalCode,
    this.amount,
    this.currency,
  });

  /// ✅ Allows you to create a new instance by overriding only some fields
  EventRequestModel copyWith({
    String? eventId,
    String? userId,
    String? title,
    String? description,
    String? address,
    String? date,
    String? time,
    int? duration,
    int? maxParticipant,
    String? type,
    String? requiredItems,
    String? image,
    List<double>? geoLocation,
    String? city,
    String? country,
    String? postalCode,
    String? amount,
    String? currency,
  }) {
    return EventRequestModel(
      eventId: eventId ?? this.eventId,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      description: description ?? this.description,
      address: address ?? this.address,
      date: date ?? this.date,
      time: time ?? this.time,
      duration: duration ?? this.duration,
      maxParticipant: maxParticipant ?? this.maxParticipant,
      type: type ?? this.type,
      requiredItems: requiredItems ?? this.requiredItems,
      image: image ?? this.image,
      geoLocation: geoLocation ?? this.geoLocation,
      city: city ?? this.city,
      country: country ?? this.country,
      postalCode: postalCode ?? this.postalCode,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (eventId != null) "eventId": eventId,
      if (userId != null) "userId": userId,
      "title": title ?? '',
      "description": description ?? '',
      "address": address ?? '',
      "date": date ?? '',
      "time": time ?? '',
      "duration": duration ?? 0,
      "maxParticipant": maxParticipant ?? 0,
      "type": type ?? 'Free',
      "requiredItems": requiredItems ?? '',
      "image": image ?? '',
      "geoLocation": geoLocation ?? const [],
      "city": city ?? '',
      "country": country ?? '',
      "postalCode": postalCode ?? '',
      "amount": amount ?? '',
      "currency": currency ?? '',
    };
  }

  factory EventRequestModel.fromJson(Map<String, dynamic> json) {
    return EventRequestModel(
      eventId: json['eventId'],
      userId: json['userId'],
      title: json['title'],
      description: json['description'],
      address: json['address'],
      date: json['date'],
      time: json['time'],
      duration: json['duration'],
      maxParticipant: json['maxParticipant'],
      type: json['type'],
      requiredItems: json['requiredItems'],
      image: json['image'],
      geoLocation: json['geoLocation'] != null
          ? List<double>.from(json['geoLocation'])
          : null,
      city: json['city'],
      country: json['country'],
      postalCode: json['postalCode'],
      amount: json['amount'],
      currency: json['currency'],
    );
  }

  String toRawJson() => jsonEncode(toJson());
}
