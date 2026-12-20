class StoryModel {
  final String id;
  final String userId;
  final String? mediaUrl;
  final String? mediaType;
  final String? caption;
  final List<String> viewers;
  final List<String> likes;
  final bool visibility;
  final int? expiresAt;

  StoryModel({
    required this.id,
    required this.userId,
    this.mediaUrl,
    this.mediaType,
    this.caption,
    this.viewers = const [],
    this.likes = const [],
    this.visibility = true,
    this.expiresAt,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json[r'$id'] ?? '',
      userId: json['userId'] ?? '',
      mediaUrl: json['mediaurl'],
      mediaType: json['mediaType'],
      caption: json['caption'],
      viewers:
          (json['viewers'] as List?)?.map((e) => e.toString()).toList() ?? [],
      likes: (json['likes'] as List?)?.map((e) => e.toString()).toList() ?? [],
      visibility: json['visibility'] ?? true,
      expiresAt: json['expiresAt'],
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'mediaurl': mediaUrl,
        'mediaType': mediaType,
        'caption': caption,
        'viewers': viewers,
        'likes': likes,
        'visibility': visibility,
        'expiresAt': expiresAt,
      };
}
