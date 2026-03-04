class PublicFeedbackModel {
  final String id;
  final String galleryId;
  final String galleryTitle;
  final String target;
  final String clientName;
  final String message;
  final DateTime createdAt;
  final String? photographerId;
  final String? photographerName;
  final String? photographerEmail;

  PublicFeedbackModel({
    required this.id,
    required this.galleryId,
    required this.galleryTitle,
    required this.target,
    required this.clientName,
    required this.message,
    required this.createdAt,
    this.photographerId,
    this.photographerName,
    this.photographerEmail,
  });

  factory PublicFeedbackModel.fromJson(Map<String, dynamic> json) {
    return PublicFeedbackModel(
      id: json['_id'] ?? '',
      galleryId: json['galleryId']?.toString() ?? '',
      galleryTitle: json['galleryTitle'] ?? '',
      target: json['target'] ?? '',
      clientName: json['clientName'] ?? '',
      message: json['message'] ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      photographerId: json['photographerId']?.toString(),
      photographerName: json['photographerName'],
      photographerEmail: json['photographerEmail'],
    );
  }
}
