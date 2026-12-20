class MatchModel {
  final String id;
  final String user1Id;
  final String user2Id;
  final int matchTimestamp;
  final String matchStatus;
  final int? matchPercentage;
  final int? lastInteractionAt;
  final String? blockedBy;

  MatchModel({
    required this.id,
    required this.user1Id,
    required this.user2Id,
    required this.matchTimestamp,
    this.matchStatus = 'active',
    this.matchPercentage,
    this.lastInteractionAt,
    this.blockedBy,
  });

  factory MatchModel.fromJson(Map<String, dynamic> json) {
    return MatchModel(
      id: json[r'$id'] ?? '',
      user1Id: json['user1Id'] ?? '',
      user2Id: json['user2Id'] ?? '',
      matchTimestamp: json['matchTimestamp'] ?? 0,
      matchStatus: json['matchStatus'] ?? 'active',
      matchPercentage: json['matchPercentage'],
      lastInteractionAt: json['lastInteractionAt'],
      blockedBy: json['blockedBy'],
    );
  }

  Map<String, dynamic> toJson() => {
        'user1Id': user1Id,
        'user2Id': user2Id,
        'matchTimestamp': matchTimestamp,
        'matchStatus': matchStatus,
        'matchPercentage': matchPercentage,
        'lastInteractionAt': lastInteractionAt,
        'blockedBy': blockedBy,
      };
}
