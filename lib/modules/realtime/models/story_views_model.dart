class StoryViewerModel {
  final String id;
  final String storyId;
  final String viewerId;
  final int viewedAt;

  StoryViewerModel({
    required this.id,
    required this.storyId,
    required this.viewerId,
    required this.viewedAt,
  });

  factory StoryViewerModel.fromJson(Map<String, dynamic> json) {
    return StoryViewerModel(
      id: json[r'$id'] ?? '',
      storyId: json['storyId'] ?? '',
      viewerId: json['viewerId'] ?? '',
      viewedAt: json['viewedAt'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'storyId': storyId,
        'viewerId': viewerId,
        'viewedAt': viewedAt,
      };
}
