class CreateImageRequestModel {
  final String? userId;
  final String? fileId;
  final String? docId;
  final String? imageId;

  CreateImageRequestModel({
    this.imageId,
    this.userId,
    this.docId,
    this.fileId,
  });

  factory CreateImageRequestModel.fromJson(Map<String, dynamic> json) {
    return CreateImageRequestModel(
      imageId: json['imageId'] as String?,
      userId: json['userId'] as String?,
      docId: json['docId'] as String?,
      fileId: json['fileId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (imageId != null) 'imageId': imageId,
      if (userId != null) 'userId': userId,
      if (docId != null) 'docId': docId,
      if (fileId != null) 'fileId': fileId,
    };
  }
}
