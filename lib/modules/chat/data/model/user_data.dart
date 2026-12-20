class UserData {
  final String? userId;
  final String? fullName;
  final String? email;
  final String? phoneNumber;
  final DateTime? dateOfBirth;
  final dynamic relationshipStatus;
  final String? gender;
  final String? profileImg;
  final String? city;
  final String? deviceToken;
  final String? country;
  final String? postalCode;
  final String? occupation;
  final String? education;
  final String? bio;
  final int? lastSeen;
  final bool? hasActiveStory;
  final bool? isPasswordCreated;
  final bool? isActive;
  final int? swipeCount;
  final int? lastSwiped;
  final bool? deleteRequested;
  final String? address;
  final double? height;
  final int? likeCount;
  final bool? isProfileCompleted;
  final int? percentageCompletion;
  final String? verification;
  final dynamic deleteReason;
  final String? id;

  UserData({
    this.userId,
    this.fullName,
    this.email,
    this.phoneNumber,
    this.dateOfBirth,
    this.relationshipStatus,
    this.gender,
    this.profileImg,
    this.city,
    this.deviceToken,
    this.country,
    this.postalCode,
    this.occupation,
    this.education,
    this.bio,
    this.lastSeen,
    this.hasActiveStory,
    this.isPasswordCreated,
    this.isActive,
    this.swipeCount,
    this.lastSwiped,
    this.deleteRequested,
    this.address,
    this.height,
    this.likeCount,
    this.isProfileCompleted,
    this.percentageCompletion,
    this.verification,
    this.deleteReason,
    this.id,
  });

  UserData copyWith({
    String? userId,
    String? fullName,
    String? email,
    String? phoneNumber,
    DateTime? dateOfBirth,
    dynamic relationshipStatus,
    String? gender,
    String? profileImg,
    String? city,
    String? deviceToken,
    String? country,
    String? postalCode,
    String? occupation,
    String? education,
    String? bio,
    int? lastSeen,
    bool? hasActiveStory,
    bool? isPasswordCreated,
    bool? isActive,
    int? swipeCount,
    int? lastSwiped,
    bool? deleteRequested,
    String? address,
    double? height,
    int? likeCount,
    bool? isProfileCompleted,
    int? percentageCompletion,
    String? verification,
    dynamic deleteReason,
    String? id,
  }) =>
      UserData(
        userId: userId ?? this.userId,
        fullName: fullName ?? this.fullName,
        email: email ?? this.email,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        dateOfBirth: dateOfBirth ?? this.dateOfBirth,
        relationshipStatus: relationshipStatus ?? this.relationshipStatus,
        gender: gender ?? this.gender,
        profileImg: profileImg ?? this.profileImg,
        city: city ?? this.city,
        deviceToken: deviceToken ?? this.deviceToken,
        country: country ?? this.country,
        postalCode: postalCode ?? this.postalCode,
        occupation: occupation ?? this.occupation,
        education: education ?? this.education,
        bio: bio ?? this.bio,
        lastSeen: lastSeen ?? this.lastSeen,
        hasActiveStory: hasActiveStory ?? this.hasActiveStory,
        isPasswordCreated: isPasswordCreated ?? this.isPasswordCreated,
        isActive: isActive ?? this.isActive,
        swipeCount: swipeCount ?? this.swipeCount,
        lastSwiped: lastSwiped ?? this.lastSwiped,
        deleteRequested: deleteRequested ?? this.deleteRequested,
        address: address ?? this.address,
        height: height ?? this.height,
        likeCount: likeCount ?? this.likeCount,
        isProfileCompleted: isProfileCompleted ?? this.isProfileCompleted,
        percentageCompletion: percentageCompletion ?? this.percentageCompletion,
        verification: verification ?? this.verification,
        deleteReason: deleteReason ?? this.deleteReason,
        id: id ?? this.id,
      );

  factory UserData.fromJson(Map<String, dynamic> json) => UserData(
        userId: json["user_id"],
        fullName: json["full_name"],
        email: json["email"],
        phoneNumber: json["phone_number"],
        dateOfBirth: json["date_of_birth"] == null
            ? null
            : DateTime.parse(json["date_of_birth"]),
        relationshipStatus: json["relationship_status"],
        gender: json["gender"],
        profileImg: json["profile_img"],
        city: json["city"],
        deviceToken: json["deviceToken"],
        country: json["country"],
        postalCode: json["postal_code"],
        occupation: json["occupation"],
        education: json["education"],
        bio: json["bio"],
        lastSeen: json["last_seen"],
        hasActiveStory: json["has_active_story"],
        isPasswordCreated: json["is_password_created"],
        isActive: json["is_active"],
        swipeCount: json["swipe_count"],
        lastSwiped: json["last_swiped"],
        deleteRequested: json["delete_requested"],
        address: json["address"],
        height: json["height"]?.toDouble(),
        likeCount: json["like_count"],
        isProfileCompleted: json["is_profile_completed"],
        percentageCompletion: json["percentage_completion"],
        verification: json["verification"],
        deleteReason: json["delete_reason"],
        id: json["\u0024id"],
      );

  Map<String, dynamic> toJson() => {
        "user_id": userId,
        "full_name": fullName,
        "email": email,
        "phone_number": phoneNumber,
        "date_of_birth":
            "${dateOfBirth!.year.toString().padLeft(4, '0')}-${dateOfBirth!.month.toString().padLeft(2, '0')}-${dateOfBirth!.day.toString().padLeft(2, '0')}",
        "relationship_status": relationshipStatus,
        "gender": gender,
        "profile_img": profileImg,
        "city": city,
        "deviceToken": deviceToken,
        "country": country,
        "postal_code": postalCode,
        "occupation": occupation,
        "education": education,
        "bio": bio,
        "last_seen": lastSeen,
        "has_active_story": hasActiveStory,
        "is_password_created": isPasswordCreated,
        "is_active": isActive,
        "swipe_count": swipeCount,
        "last_swiped": lastSwiped,
        "delete_requested": deleteRequested,
        "address": address,
        "height": height,
        "like_count": likeCount,
        "is_profile_completed": isProfileCompleted,
        "percentage_completion": percentageCompletion,
        "verification": verification,
        "delete_reason": deleteReason,
        "\u0024id": id,
      };
}
