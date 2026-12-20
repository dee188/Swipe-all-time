class DeepLinkRequestModel {
  final String id;
  final String type;
  final String title;
  final String description;
  final String? imageUrl;

  DeepLinkRequestModel({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    this.imageUrl,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
      };

  factory DeepLinkRequestModel.fromJson(Map<String, dynamic> json) =>
      DeepLinkRequestModel(
        id: json['id'] ?? '',
        type: json['type'] ?? '',
        title: json['title'] ?? '',
        description: json['description'] ?? '',
        imageUrl: json['imageUrl'],
      );
}
