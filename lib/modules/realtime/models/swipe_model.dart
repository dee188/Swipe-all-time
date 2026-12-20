class SwipeModel {
  final String id;
  final String swiperUserId;
  final String targetUserId;
  final String? action;
  final int? percentage;
  final int? timestamp;
  final String? feature;

  SwipeModel({
    required this.id,
    required this.swiperUserId,
    required this.targetUserId,
    this.action,
    this.percentage,
    this.timestamp,
    this.feature,
  });

  factory SwipeModel.fromJson(Map<String, dynamic> json) {
    return SwipeModel(
      id: json[r'$id'] ?? '',
      swiperUserId: json['swiperUserId'] ?? '',
      targetUserId: json['targetUserId'] ?? '',
      action: json['action'],
      percentage: json['percentage'],
      timestamp: json['timestamp'],
      feature: json['feature'],
    );
  }

  Map<String, dynamic> toJson() => {
        'swiperUserId': swiperUserId,
        'targetUserId': targetUserId,
        'action': action,
        'percentage': percentage,
        'timestamp': timestamp,
        'feature': feature,
      };
}
