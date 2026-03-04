import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../config/api_config.dart';
import '../../models/gallery_model.dart';
import '../../models/photo_model.dart';
import '../../services/gallery_service.dart';

class SharedGalleryScreen extends StatefulWidget {
  final String galleryId;

  const SharedGalleryScreen({Key? key, required this.galleryId})
      : super(key: key);

  @override
  State<SharedGalleryScreen> createState() => _SharedGalleryScreenState();
}

class _SharedGalleryScreenState extends State<SharedGalleryScreen> {
  final _galleryService = GalleryService();
  bool _isLoading = true;
  GalleryModel? _gallery;
  List<PhotoModel> _photos = [];
  String? _error;
  String _clientToken = '';
  Set<String> _favoritePhotoIds = <String>{};
  bool _showOnlyFavorites = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final dio = Dio();
      final response = await dio
          .get('${ApiConfig.baseUrl}/galleries/public/${widget.galleryId}');
      final token = await _ensureClientToken();
      final favorites = await _galleryService.getPublicFavorites(
        galleryId: widget.galleryId,
        clientToken: token,
      );

      if (!mounted) return;
      setState(() {
        _gallery = GalleryModel.fromJson(response.data['gallery']);
        _photos = (response.data['photos'] as List)
            .map((e) => PhotoModel.fromJson(e))
            .toList();
        _clientToken = token;
        _favoritePhotoIds = favorites;
        _isLoading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _error = 'Не удалось загрузить галерею.';
          _isLoading = false;
        });
      }
    }
  }

  Future<String> _ensureClientToken() async {
    final prefs = await SharedPreferences.getInstance();
    final key = 'gallery_client_token_${widget.galleryId}';
    final current = prefs.getString(key);
    if (current != null && current.isNotEmpty) {
      return current;
    }
    final generated =
        '${DateTime.now().millisecondsSinceEpoch}_${math.Random().nextInt(1 << 31)}';
    await prefs.setString(key, generated);
    return generated;
  }

  Future<void> _downloadImage(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
        mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Не удалось открыть ссылку для скачивания')),
      );
    }
  }

  Future<void> _toggleFavorite(String photoId) async {
    final previous = Set<String>.from(_favoritePhotoIds);
    final isFavNow = _favoritePhotoIds.contains(photoId);
    setState(() {
      if (isFavNow) {
        _favoritePhotoIds.remove(photoId);
      } else {
        _favoritePhotoIds.add(photoId);
      }
    });

    try {
      final savedState = await _galleryService.togglePublicFavorite(
        galleryId: widget.galleryId,
        photoId: photoId,
        clientToken: _clientToken,
      );
      if (!mounted) return;
      setState(() {
        if (savedState) {
          _favoritePhotoIds.add(photoId);
        } else {
          _favoritePhotoIds.remove(photoId);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _favoritePhotoIds = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Не удалось обновить избранное')),
      );
    }
  }

  Future<void> _openFeedbackSheet() async {
    final nameController = TextEditingController();
    final messageController = TextEditingController();
    String target = 'photographer';
    bool sending = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateModal) {
            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(context).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Отзыв',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Ваше имя (необязательно)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: target,
                    decoration: const InputDecoration(
                      labelText: 'Кому отправить',
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                          value: 'photographer', child: Text('Фотографу')),
                      DropdownMenuItem(
                          value: 'studio',
                          child: Text('Студии / администрации')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        setStateModal(() => target = v);
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: messageController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Ваш текст',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: sending
                          ? null
                          : () async {
                              if (messageController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                      content: Text('Введите текст отзыва')),
                                );
                                return;
                              }
                              setStateModal(() => sending = true);
                              try {
                                await _galleryService.sendPublicFeedback(
                                  galleryId: widget.galleryId,
                                  message: messageController.text.trim(),
                                  clientName: nameController.text.trim(),
                                  target: target,
                                );
                                if (mounted) {
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(this.context)
                                      .showSnackBar(
                                    const SnackBar(
                                        content: Text('Отзыв отправлен')),
                                  );
                                }
                              } catch (_) {
                                if (mounted) {
                                  ScaffoldMessenger.of(this.context)
                                      .showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Не удалось отправить отзыв')),
                                  );
                                }
                              } finally {
                                if (mounted)
                                  setStateModal(() => sending = false);
                              }
                            },
                      child: sending
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Отправить'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_error != null || _gallery == null) {
      return Scaffold(
        body: Center(
          child: Text(
            _error ?? 'Галерея не найдена',
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;
        final gallery = _gallery!;
        final coverStyle =
            isDesktop ? gallery.coverStyleDesktop : gallery.coverStyleMobile;
        final isDark = gallery.colorScheme == 'dark';
        final bgColor =
            isDark ? const Color(0xFF0F1115) : const Color(0xFFF3F4F6);
        final sheetColor = isDark ? const Color(0xFF151922) : Colors.white;
        final textColor =
            isDark ? const Color(0xFFF5F7FA) : const Color(0xFF161A22);
        final mutedColor =
            isDark ? const Color(0xFF9EA5B3) : const Color(0xFF6B7280);
        final showMenuLabels = gallery.menuIconsStyle == 'with_labels';
        final titleSize = _titleSizeValue(gallery.titleSize, isDesktop);
        final spacing = _spacingValue(gallery.photoSpacing);

        final visiblePhotos = _showOnlyFavorites
            ? _photos.where((p) => _favoritePhotoIds.contains(p.id)).toList()
            : _photos;

        return Scaffold(
          backgroundColor: bgColor,
          floatingActionButton: FloatingActionButton(
            onPressed: _openFeedbackSheet,
            backgroundColor: isDark ? const Color(0xFF1F2937) : Colors.black,
            child: const Icon(Icons.chat_bubble_outline, color: Colors.white),
          ),
          body: CustomScrollView(
            slivers: [
              if (coverStyle == 'horizontal' || coverStyle == 'vertical')
                SliverAppBar(
                  expandedHeight: _coverHeight(coverStyle, isDesktop),
                  pinned: true,
                  backgroundColor: Colors.black,
                  flexibleSpace: FlexibleSpaceBar(
                    centerTitle: true,
                    title: Text(
                      gallery.title,
                      style: TextStyle(
                        fontSize: titleSize * 0.7,
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        shadows: const [
                          Shadow(color: Colors.black54, blurRadius: 6)
                        ],
                      ),
                    ),
                    background: gallery.coverPhoto != null
                        ? Image.network(gallery.coverPhoto!, fit: BoxFit.cover)
                        : Container(color: Colors.black45),
                  ),
                ),
              SliverToBoxAdapter(
                child: Container(
                  color: sheetColor,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Column(
                    children: [
                      Text(
                        gallery.title,
                        style: TextStyle(
                            fontSize: titleSize,
                            fontWeight: FontWeight.w700,
                            color: textColor),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd MMMM yyyy').format(gallery.createdAt),
                        style: TextStyle(color: mutedColor, fontSize: 12),
                      ),
                      if (gallery.description != null &&
                          gallery.description!.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          gallery.description!,
                          style: TextStyle(color: mutedColor, fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 14,
                        alignment: WrapAlignment.center,
                        children: [
                          _TopMenuItem(
                              icon: Icons.folder_open_outlined,
                              label: showMenuLabels ? 'Проект' : '',
                              color: mutedColor),
                          GestureDetector(
                            onTap: () => setState(
                                () => _showOnlyFavorites = !_showOnlyFavorites),
                            child: _TopMenuItem(
                              icon: _showOnlyFavorites
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              label: showMenuLabels
                                  ? 'Избранное (${_favoritePhotoIds.length})'
                                  : '',
                              color: _showOnlyFavorites
                                  ? const Color(0xFFE11D48)
                                  : mutedColor,
                            ),
                          ),
                          _TopMenuItem(
                              icon: Icons.settings_outlined,
                              label: showMenuLabels ? 'Настройки' : '',
                              color: mutedColor),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.all(spacing),
                sliver: SliverToBoxAdapter(
                  child: _MasonryGrid(
                    photos: visiblePhotos,
                    favorites: _favoritePhotoIds,
                    onToggleFavorite: _toggleFavorite,
                    onDownload: _downloadImage,
                    spacing: spacing,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        );
      },
    );
  }

  double _spacingValue(String spacing) {
    switch (spacing) {
      case 'large':
        return 14;
      case 'medium':
        return 10;
      case 'small':
      default:
        return 6;
    }
  }

  double _titleSizeValue(String titleSize, bool isDesktop) {
    switch (titleSize) {
      case 'small':
        return isDesktop ? 24 : 20;
      case 'large':
        return isDesktop ? 40 : 30;
      case 'medium':
      default:
        return isDesktop ? 32 : 24;
    }
  }

  double _coverHeight(String coverStyle, bool isDesktop) {
    if (coverStyle == 'vertical') {
      return isDesktop ? 560 : 500;
    }
    return isDesktop ? 360 : 280;
  }
}

class _MasonryGrid extends StatelessWidget {
  final List<PhotoModel> photos;
  final Set<String> favorites;
  final Future<void> Function(String) onDownload;
  final Future<void> Function(String) onToggleFavorite;
  final double spacing;

  const _MasonryGrid({
    required this.photos,
    required this.favorites,
    required this.onDownload,
    required this.onToggleFavorite,
    required this.spacing,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final columnsCount = width > 1400
        ? 4
        : width > 1000
            ? 3
            : width > 650
                ? 2
                : 1;
    final columns = List.generate(columnsCount, (_) => <PhotoModel>[]);
    for (var i = 0; i < photos.length; i++) {
      columns[i % columnsCount].add(photos[i]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < columns.length; i++) ...[
          Expanded(
            child: Column(
              children: columns[i]
                  .map(
                    (photo) => Padding(
                      padding: EdgeInsets.only(bottom: spacing),
                      child: _PhotoTile(
                        photo: photo,
                        isFavorite: favorites.contains(photo.id),
                        onFavorite: () => onToggleFavorite(photo.id),
                        onDownload: () => onDownload(photo.url),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          if (i != columns.length - 1) SizedBox(width: spacing),
        ],
      ],
    );
  }
}

class _PhotoTile extends StatelessWidget {
  final PhotoModel photo;
  final bool isFavorite;
  final VoidCallback onFavorite;
  final VoidCallback onDownload;

  const _PhotoTile({
    required this.photo,
    required this.isFavorite,
    required this.onFavorite,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final hash = photo.id.hashCode.abs();
    final ratio = 0.78 + (hash % 45) / 100;

    return AspectRatio(
      aspectRatio: ratio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(2),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              photo.url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  Container(color: Colors.grey.shade300),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  _TileIconButton(
                    icon: Icons.download_outlined,
                    onTap: onDownload,
                  ),
                  const SizedBox(width: 6),
                  _TileIconButton(
                    icon: isFavorite ? Icons.favorite : Icons.favorite_border,
                    iconColor:
                        isFavorite ? const Color(0xFFE11D48) : Colors.white,
                    onTap: onFavorite,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TileIconButton extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _TileIconButton({
    required this.icon,
    required this.onTap,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: Colors.black45,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, size: 16, color: iconColor),
      ),
    );
  }
}

class _TopMenuItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const _TopMenuItem({
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color),
        if (label.isNotEmpty) ...[
          const SizedBox(width: 6),
          Text(label, style: TextStyle(color: color, fontSize: 13)),
        ],
      ],
    );
  }
}
