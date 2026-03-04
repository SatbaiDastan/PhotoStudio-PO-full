class GalleryModel {
  final String id;
  final String title;
  final String? description;
  final String photographerId;
  final String? coverPhoto;
  final DateTime createdAt;
  final String coverStyleDesktop;
  final String coverStyleMobile;
  final String photoSpacing;
  final String typography;
  final String colorScheme;
  final String titleSize;
  final String desktopLayout;
  final String mobileLayout;
  final String menuIconsStyle;

  GalleryModel({
    required this.id,
    required this.title,
    this.description,
    required this.photographerId,
    this.coverPhoto,
    required this.createdAt,
    this.coverStyleDesktop = 'horizontal',
    this.coverStyleMobile = 'horizontal',
    this.photoSpacing = 'small',
    this.typography = 'elegante',
    this.colorScheme = 'light',
    this.titleSize = 'medium',
    this.desktopLayout = 'rows',
    this.mobileLayout = 'columns',
    this.menuIconsStyle = 'with_labels',
  });

  factory GalleryModel.fromJson(Map<String, dynamic> json) {
    return GalleryModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'],
      photographerId: json['photographer'] ?? '',
      coverPhoto: json['coverPhoto'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      coverStyleDesktop: json['coverStyleDesktop'] ?? 'horizontal',
      coverStyleMobile: json['coverStyleMobile'] ?? 'horizontal',
      photoSpacing: json['photoSpacing'] ?? 'small',
      typography: json['typography'] ?? 'elegante',
      colorScheme: json['colorScheme'] ?? 'light',
      titleSize: json['titleSize'] ?? 'medium',
      desktopLayout: json['desktopLayout'] ?? 'rows',
      mobileLayout: json['mobileLayout'] ?? 'columns',
      menuIconsStyle: json['menuIconsStyle'] ?? 'with_labels',
    );
  }
}
