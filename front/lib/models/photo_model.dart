class PhotoModel {
  final String id;
  final String galleryId;
  final String url;
  final String publicId;
  final int? size;
  final String? format;
  final DateTime createdAt;

  PhotoModel({
    required this.id,
    required this.galleryId,
    required this.url,
    required this.publicId,
    this.size,
    this.format,
    required this.createdAt,
  });

  factory PhotoModel.fromJson(Map<String, dynamic> json) {
    return PhotoModel(
      id: json['_id'] ?? '',
      galleryId: json['galleryId'] ?? '',
      url: json['url'] ?? '',
      publicId: json['publicId'] ?? '',
      size: json['size'],
      format: json['format'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}
