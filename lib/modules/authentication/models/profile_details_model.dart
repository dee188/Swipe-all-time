import 'dart:convert';

ProfileModel profileModelFromJson(String str) =>
    ProfileModel.fromJson(json.decode(str));

String profileModelToJson(ProfileModel data) => json.encode(data.toJson());

class ProfileModel {
  String? message;
  ProfileDetailsInfo? data;

  ProfileModel({
    this.message,
    this.data,
  });

  ProfileModel copyWith({
    String? message,
    ProfileDetailsInfo? data,
  }) =>
      ProfileModel(
        message: message ?? this.message,
        data: data ?? this.data,
      );

  factory ProfileModel.fromJson(Map<String, dynamic> json) => ProfileModel(
        message: json["message"],
        data: json["data"] == null
            ? null
            : ProfileDetailsInfo.fromJson(json["data"]),
      );

  Map<String, dynamic> toJson() => {
        "message": message,
        "data": data?.toJson(),
      };
}

class ProfileDetailsInfo {
  String? id;
  String? fullName;
  DateTime? dateOfBirth;
  String? bio;
  String? profileImage;
  dynamic height;
  String? occupation;
  final bool? isLoading;
  List<Collections>? collections;
  String? education;
  String? gender;
  List<String>? images;
  List<AudioInfo>? audios;
  DateTime? createdAt;
  DateTime? updatedAt;
  String? relationshipStatus;
  final dynamic percentageCompletion;
  final String? religion;
  Location? location;
  Socials? socials;

  ProfileDetailsInfo({
    this.id,
    this.fullName,
    this.dateOfBirth,
    this.bio,
    this.percentageCompletion,
    this.height,
    this.profileImage,
    this.religion,
    this.occupation,
    this.isLoading,
    this.audios,
    this.education,
    this.relationshipStatus,
    this.collections,
    this.gender,
    this.images,
    this.location,
    this.socials,
    this.createdAt,
    this.updatedAt,
  });

  ProfileDetailsInfo copyWith({
    String? id,
    String? fullName,
    DateTime? dateOfBirth,
    String? bio,
    dynamic height,
    String? profileImage,
    String? occupation,
    bool? isLoading,
    List<AudioInfo>? audios,
    String? relationshipStatus,
    String? education,
    String? gender,
    List<String>? images,
    Location? location,
    List<Collections>? collections,
    Socials? socials,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      ProfileDetailsInfo(
        id: id ?? this.id,
        fullName: fullName ?? this.fullName,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        relationshipStatus: relationshipStatus ?? this.relationshipStatus,
        bio: bio ?? this.bio,
        height: height ?? this.height,
        occupation: occupation ?? this.occupation,
        education: education ?? this.education,
        isLoading: isLoading ?? this.isLoading,
        gender: gender ?? this.gender,
        images: images ?? this.images,
        location: location ?? this.location,
        collections: collections ?? this.collections,
        socials: socials ?? this.socials,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        profileImage: profileImage ?? this.profileImage,
        audios: audios ?? this.audios,
      );

  factory ProfileDetailsInfo.fromJson(Map<String, dynamic> json) =>
      ProfileDetailsInfo(
        id: json["\u0024id"],
        fullName: json["full_name"],
        dateOfBirth: json["date_of_birth"] == null
            ? null
            : DateTime.parse(json["date_of_birth"]),
        bio: json["bio"],
        religion: json["religion"],
        height: json["height"],
        occupation: json["occupation"],
        education: json["education"],
        gender: json["gender"],

        // images: json["images"] == null ? [] : List<String>.from(json["images"]!.map((x) => x)),
        location: json["location"] == null
            ? null
            : Location.fromJson(json["location"]),
        relationshipStatus: json["relationship_status"],
        collections: json["collections"] == null
            ? []
            : List<Collections>.from(
                json["collections"]!.map((x) => Collections.fromJson(x))),
        socials:
            json["socials"] == null ? null : Socials.fromJson(json["socials"]),
        percentageCompletion: json["percentage_completion"],
        createdAt: json["created_at"] == null
            ? null
            : DateTime.parse(json["created_at"]),
        updatedAt: json["updated_at"] == null
            ? null
            : DateTime.parse(json["updated_at"]),
        profileImage: json["profile_img"],
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "full_name": fullName,
        "date_of_birth":
            "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "bio": bio,
        "height": height,
        "occupation": occupation,
        "education": education,
        "gender": gender,
        "religion": religion,
        "percentage_completion": percentageCompletion,
        "relationship_status": relationshipStatus,
        "location": location?.toJson(),
        "collections": collections == null
            ? []
            : List<dynamic>.from(collections!.map((x) => x.toJson())),
        "socials": socials?.toJson(),
        "images":
            images == null ? [] : List<dynamic>.from(images!.map((x) => x)),
        "created_at": createdAt?.toIso8601String(),
        "updated_at": updatedAt?.toIso8601String(),
      };
}

class AudioInfo {
  final String url;
  final String topic;

  AudioInfo({required this.url, required this.topic});

  // Convert from JSON to AudioInfo
  factory AudioInfo.fromJson(Map<String, dynamic> json) {
    return AudioInfo(
      url: json['url'] as String,
      topic: json['topic'] as String,
    );
  }

  // Convert AudioInfo to JSON
  Map<String, dynamic> toJson() {
    return {
      'url': url,
      'topic': topic,
    };
  }
}

class AudioInfo2 {
  final String topic;
  final String fileId;

  AudioInfo2({
    required this.topic,
    required this.fileId,
  });

  factory AudioInfo2.fromJson(Map<String, dynamic> json) {
    return AudioInfo2(
      topic: json['topic'],
      fileId: json['file_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'topic': topic,
      'file_id': fileId,
    };
  }
}

class Collections {
  String? userId;
  String? type;
  String? topic;
  String? fileId;
  String? documentId;
  String? promptQuestion;
  String? promptAnswer;
  dynamic collectionsCollectionId;
  List<dynamic>? likes;
  List<dynamic>? comments;
  String? id;
  DateTime? createdAt;
  DateTime? updatedAt;
  List<dynamic>? permissions;
  String? databaseId;
  String? collectionId;

  Collections({
    this.userId,
    this.type,
    this.topic,
    this.fileId,
    this.documentId,
    this.promptQuestion,
    this.promptAnswer,
    this.collectionsCollectionId,
    this.likes,
    this.comments,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.permissions,
    this.databaseId,
    this.collectionId,
  });

  Collections copyWith({
    String? userId,
    String? type,
    String? topic,
    String? fileId,
    String? documentId,
    String? promptQuestion,
    String? promptAnswer,
    dynamic collectionsCollectionId,
    List<dynamic>? likes,
    List<dynamic>? comments,
    String? id,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<dynamic>? permissions,
    String? databaseId,
    String? collectionId,
  }) =>
      Collections(
        userId: userId ?? this.userId,
        type: type ?? this.type,
        topic: topic ?? this.topic,
        promptQuestion: promptQuestion ?? this.promptQuestion,
        promptAnswer: promptAnswer ?? this.promptAnswer,
        collectionsCollectionId:
            collectionsCollectionId ?? this.collectionsCollectionId,
        likes: likes ?? this.likes,
        comments: comments ?? this.comments,
        id: id ?? this.id,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        permissions: permissions ?? this.permissions,
        databaseId: databaseId ?? this.databaseId,
        collectionId: collectionId ?? this.collectionId,
        fileId: fileId ?? this.fileId,
        documentId: documentId ?? this.documentId,
      );

  factory Collections.fromJson(Map<String, dynamic> json) => Collections(
        userId: json["user_id"],
        type: json["type"],
        topic: json["topic"],
        fileId: json["file_id"],
        promptQuestion: json["prompt_question"],
        promptAnswer: json["prompt_answer"],
        collectionsCollectionId: json["collection_id"],
        likes: json["likes"] == null
            ? []
            : List<dynamic>.from(json["likes"]!.map((x) => x)),
        comments: json["comments"] == null
            ? []
            : List<dynamic>.from(json["comments"]!.map((x) => x)),
        id: json["\u0024id"],
        createdAt: json["\u0024createdAt"] == null
            ? json["created_at"] == null
                ? null
                : DateTime.parse(json["created_at"])
            : DateTime.parse(json["\u0024createdAt"]),
        updatedAt: json["\u0024updatedAt"] == null
            ? null
            : DateTime.parse(json["\u0024updatedAt"]),
        permissions: json["\u0024permissions"] == null
            ? []
            : List<dynamic>.from(json["\u0024permissions"]!.map((x) => x)),
        databaseId: json["\u0024databaseId"],
        collectionId: json["\u0024collectionId"],
        documentId: json["document_id"],
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "type": type,
        "topic": topic,
        "prompt_question": promptQuestion,
        "prompt_answer": promptAnswer,
        "collection_id": collectionsCollectionId,
        "likes": likes == null ? [] : List<dynamic>.from(likes!.map((x) => x)),
        "comments":
            comments == null ? [] : List<dynamic>.from(comments!.map((x) => x)),
        "\u0024id": id,
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
        "\u0024permissions": permissions == null
            ? []
            : List<dynamic>.from(permissions!.map((x) => x)),
        "\u0024databaseId": databaseId,
        "\u0024collectionId": collectionId,
        "document_id": documentId,
      };
}

class Location {
  String? address;
  String? city;
  String? country;
  String? postalCode;

  Location({
    this.address,
    this.city,
    this.country,
    this.postalCode,
  });

  Location copyWith({
    String? address,
    String? city,
    String? country,
    String? postalCode,
  }) =>
      Location(
        address: address ?? this.address,
        city: city ?? this.city,
        country: country ?? this.country,
        postalCode: postalCode ?? this.postalCode,
      );

  factory Location.fromJson(Map<String, dynamic> json) => Location(
        address: json["address"],
        city: json["city"],
        country: json["country"],
        postalCode: json["postal_code"],
      );

  Map<String, dynamic> toJson() => {
        "address": address,
        "city": city,
        "country": country,
        "postal_code": postalCode,
      };
}

class Socials {
  String? twitter;
  String? instagram;
  String? facebook;

  Socials({
    this.twitter,
    this.instagram,
    this.facebook,
  });

  Socials copyWith({
    String? twitter,
    String? instagram,
    String? facebook,
  }) =>
      Socials(
        twitter: twitter ?? this.twitter,
        instagram: instagram ?? this.instagram,
        facebook: facebook ?? this.facebook,
      );

  factory Socials.fromJson(Map<String, dynamic> json) => Socials(
        twitter: json["twitter"],
        instagram: json["instagram"],
        facebook: json["facebook"],
      );

  Map<String, dynamic> toJson() => {
        "twitter": twitter,
        "instagram": instagram,
        "facebook": facebook,
      };
}
