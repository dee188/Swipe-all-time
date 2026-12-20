import 'dart:convert';

class MatchInsightModel {
  final int? statusCode;
  final bool? success;
  final List<dynamic>? swipes;
  final int? swipesPercentage;
  final int? matchesPercentage;

  MatchInsightModel({
    this.statusCode,
    this.success,
    this.swipes,
    this.swipesPercentage,
    this.matchesPercentage,
  });

  MatchInsightModel copyWith({
    int? statusCode,
    bool? success,
    List<dynamic>? swipes,
    int? swipesPercentage,
    int? matchesPercentage,
  }) =>
      MatchInsightModel(
        statusCode: statusCode ?? this.statusCode,
        success: success ?? this.success,
        swipes: swipes ?? this.swipes,
        swipesPercentage: swipesPercentage ?? this.swipesPercentage,
        matchesPercentage: matchesPercentage ?? this.matchesPercentage,
      );

  factory MatchInsightModel.fromRawJson(String str) =>
      MatchInsightModel.fromJson(json.decode(str));

  String toRawJson() => json.encode(toJson());

  factory MatchInsightModel.fromJson(Map<String, dynamic> json) =>
      MatchInsightModel(
        statusCode: json["statusCode"],
        success: json["success"],
        swipes: json["swipes"] == null
            ? []
            : List<dynamic>.from(json["swipes"]!.map((x) => x)),
        swipesPercentage: json["swipesPercentage"],
        matchesPercentage: json["matchesPercentage"],
      );

  Map<String, dynamic> toJson() => {
        "statusCode": statusCode,
        "success": success,
        "swipes":
            swipes == null ? [] : List<dynamic>.from(swipes!.map((x) => x)),
        "swipesPercentage": swipesPercentage,
        "matchesPercentage": matchesPercentage,
      };
}
