import 'dart:convert';

JoinedGoalResponse joinedGoalResponseFromJson(String str) =>
    JoinedGoalResponse.fromJson(json.decode(str));

String joinedGoalResponseToJson(JoinedGoalResponse data) =>
    json.encode(data.toJson());

class JoinedGoalResponse {
  final List<JoinedGoalInfo>? data;

  JoinedGoalResponse({
    this.data,
  });

  JoinedGoalResponse copyWith({
    List<JoinedGoalInfo>? data,
  }) =>
      JoinedGoalResponse(
        data: data ?? this.data,
      );

  factory JoinedGoalResponse.fromJson(Map<String, dynamic> json) =>
      JoinedGoalResponse(
        data: json["data"] == null
            ? []
            : List<JoinedGoalInfo>.from(
                json["data"]!.map((x) => JoinedGoalInfo.fromJson(x))),
      );

  Map<String, dynamic> toJson() => {
        "data": data == null
            ? []
            : List<dynamic>.from(data!.map((x) => x.toJson())),
      };
}

class JoinedGoalInfo {
  final String? id;
  final String? userId;
  final String? fullName;
  final String? profileImg;
  final String? goalId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JoinedGoalInfo({
    this.id,
    this.userId,
    this.fullName,
    this.profileImg,
    this.goalId,
    this.createdAt,
    this.updatedAt,
  });

  JoinedGoalInfo copyWith({
    String? id,
    String? userId,
    String? fullName,
    String? profileImg,
    String? goalId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) =>
      JoinedGoalInfo(
        id: id ?? this.id,
        userId: userId ?? this.userId,
        fullName: fullName ?? this.fullName,
        profileImg: profileImg ?? this.profileImg,
        goalId: goalId ?? this.goalId,
        createdAt: createdAt ?? this.createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
      );

  factory JoinedGoalInfo.fromJson(Map<String, dynamic> json) => JoinedGoalInfo(
        id: json["\u0024id"],
        userId: json["user_id"],
        fullName: json["full_name"],
        profileImg: json["profile_img"],
        goalId: json["goal_id"],
        createdAt: json["\u0024createdAt"] == null
            ? null
            : DateTime.parse(json["\u0024createdAt"]),
        // updatedAt: json["\u0024updatedAt"] == null
        //     ? null
        //     : DateTime.parse(json["\u0024updatedAt"]),
      );

  Map<String, dynamic> toJson() => {
        "\u0024id": id,
        "user_id": userId,
        "full_name": fullName,
        "profile_img": profileImg,
        "goal_id": goalId,
        "\u0024createdAt": createdAt?.toIso8601String(),
        "\u0024updatedAt": updatedAt?.toIso8601String(),
      };
}

///
///
///
// import 'dart:convert';

// JoinedGoalResponse joinedGoalResponseFromJson(String str) =>
//     JoinedGoalResponse.fromJson(json.decode(str));

// String joinedGoalResponseToJson(JoinedGoalResponse data) =>
//     json.encode(data.toJson());

// class JoinedGoalResponse {
//   final List<JoinedGoalInfo>? data;

//   JoinedGoalResponse({
//     this.data,
//   });

//   factory JoinedGoalResponse.fromJson(Map<String, dynamic> json) =>
//       JoinedGoalResponse(
//         data: json["data"] == null
//             ? []
//             : List<JoinedGoalInfo>.from(
//                 json["data"]!.map((x) => JoinedGoalInfo.fromJson(x))),
//       );

//   Map<String, dynamic> toJson() => {
//         "data": data == null
//             ? []
//             : List<dynamic>.from(data!.map((x) => x.toJson())),
//       };
// }

// class JoinedGoalInfo {
//   final String? id;
//   final String? userId;
//   final String? fullName;
//   final String? profileImg;
//   final DateTime? createdAt;
//   final DateTime? updatedAt;

//   JoinedGoalInfo({
//     this.id,
//     this.userId,
//     this.fullName,
//     this.profileImg,
//     this.createdAt,
//     this.updatedAt,
//   });

//   factory JoinedGoalInfo.fromJson(Map<String, dynamic> json) => JoinedGoalInfo(
//         id: json["\u0024id"],
//         userId: json["user_id"],
//         fullName: json["full_name"],
//         profileImg: json["profile_img"],
//         createdAt: json["\u0024createdAt"] == null
//             ? null
//             : DateTime.parse(json["\u0024createdAt"]),
//         updatedAt: json["\u0024updatedAt"] == null
//             ? null
//             : DateTime.parse(json["\u0024updatedAt"]),
//       );

//   Map<String, dynamic> toJson() => {
//         "\u0024id": id,
//         "user_id": userId,
//         "full_name": fullName,
//         "profile_img": profileImg,
//         "\u0024createdAt": createdAt?.toIso8601String(),
//         "\u0024updatedAt": updatedAt?.toIso8601String(),
//       };
// }
