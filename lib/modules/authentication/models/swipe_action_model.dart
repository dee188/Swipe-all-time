class SwipeAction {
  final String swiperUserId;
  final String targetUserId;
  final String action;
  final double matchPercentage;
  final String feature;

  SwipeAction({
    required this.swiperUserId,
    required this.targetUserId,
    required this.action,
    required this.matchPercentage,
    required this.feature,
  });

  factory SwipeAction.fromJson(Map<String, dynamic> json) {
    return SwipeAction(
      swiperUserId: json['swiper_user_id'] as String,
      targetUserId: json['target_user_id'] as String,
      action: json['action'] as String,
      matchPercentage: (json['match_percentage'] as num).toDouble(),
      feature: json['feature'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'swiper_user_id': swiperUserId,
      'target_user_id': targetUserId,
      'action': action,
      'match_percentage': matchPercentage,
      'feature': feature,
    };
  }
}
