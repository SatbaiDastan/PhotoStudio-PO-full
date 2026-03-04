import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/gallery_model.dart';
import '../../models/photo_model.dart';
import '../../services/gallery_service.dart';
import 'gallery_settings_sheet.dart';
import '../../config/api_config.dart';

class GalleryPhotosScreen extends StatefulWidget {
  final GalleryModel gallery;

  const GalleryPhotosScreen({Key? key, required this.gallery})
      : super(key: key);

  @override
  State<GalleryPhotosScreen> createState() => _GalleryPhotosScreenState();
}

class _GalleryPhotosScreenState extends State<GalleryPhotosScreen> {
  final GalleryService _galleryService = GalleryService();
  List<PhotoModel> _photos = [];
  bool _isLoading = true;
  bool _isUploading = false;
  double _uploadProgress = 0.0;
  late GalleryModel _currentGallery;
  bool _selectionMode = false;
  final Set<String> _selectedPhotoIds = <String>{};

  @override
  void initState() {
    super.initState();
    _currentGallery = widget.gallery;
    _loadPhotos();
  }

  Future<void> _loadPhotos() async {
    setState(() => _isLoading = true);
    try {
      final photos = await _galleryService.getGalleryPhotos(widget.gallery.id);
      setState(() {
        _photos = photos;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки фото: $e')),
      );
    }
  }

  Future<void> _pickAndUploadPhotos() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: true,
        type: FileType.image,
        withData: kIsWeb,
      );
      if (result == null || result.files.isEmpty) return;

      setState(() {
        _isUploading = true;
        _uploadProgress = 0.0;
      });

      await _galleryService.uploadPhotos(
        galleryId: _currentGallery.id,
        files: result.files,
        onProgress: (sent, total) {
          setState(() => _uploadProgress = sent / total);
        },
      );

      setState(() => _isUploading = false);
      await _loadPhotos();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка загрузки: $e')),
      );
    }
  }

  Future<void> _deleteSelectedPhotos() async {
    if (_selectedPhotoIds.isEmpty) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удалить выбранные фото'),
        content: Text('Удалить ${_selectedPhotoIds.length} фото?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Удалить')),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      final targets =
          _photos.where((p) => _selectedPhotoIds.contains(p.id)).toList();
      for (final photo in targets) {
        await _galleryService.deletePhoto(photo.id);
      }
      if (!mounted) return;
      setState(() {
        _selectedPhotoIds.clear();
        _selectionMode = false;
      });
      await _loadPhotos();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Выбранные фото удалены')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка удаления: $e')),
        );
      }
    }
  }

  Future<void> _deleteGallery() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Удаление папки'),
        content: const Text(
            'Удалить эту папку и все фото без возможности восстановления?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Отмена')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Удалить', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    try {
      await _galleryService.deleteGallery(_currentGallery.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Папка удалена')),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ошибка удаления папки: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectionMode
            ? 'Выбрано: ${_selectedPhotoIds.length}'
            : _currentGallery.title),
        actions: [
          if (_selectionMode)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Удалить выбранные',
              onPressed:
                  _selectedPhotoIds.isEmpty ? null : _deleteSelectedPhotos,
            ),
          if (_selectionMode)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Отменить выбор',
              onPressed: () {
                setState(() {
                  _selectionMode = false;
                  _selectedPhotoIds.clear();
                });
              },
            ),
          IconButton(
            icon: const Icon(Icons.display_settings_outlined),
            tooltip: 'Настройки дизайна',
            onPressed: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => GallerySettingsSheet(
                  gallery: _currentGallery,
                  onUpdated: (updatedGallery) {
                    setState(() {
                      _currentGallery = updatedGallery;
                    });
                  },
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Поделиться папкой',
            onPressed: () {
              final publicLink =
                  '${ApiConfig.socketUrl}/#/gallery/${_currentGallery.id}';
              Clipboard.setData(ClipboardData(text: publicLink));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Ссылка скопирована в буфер обмена')),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_forever_outlined),
            tooltip: 'Удалить папку',
            onPressed: _deleteGallery,
          ),
        ],
      ),
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : _photos.isEmpty
                  ? Center(
                      child: Text(
                        'Нет фотографий.\nНажмите + чтобы загрузить.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 16),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(8),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: _photos.length,
                      itemBuilder: (context, index) {
                        final photo = _photos[index];
                        final selected = _selectedPhotoIds.contains(photo.id);
                        return InkWell(
                          onTap: () {
                            if (!_selectionMode) return;
                            setState(() {
                              if (selected) {
                                _selectedPhotoIds.remove(photo.id);
                              } else {
                                _selectedPhotoIds.add(photo.id);
                              }
                            });
                          },
                          onLongPress: () {
                            setState(() {
                              _selectionMode = true;
                              _selectedPhotoIds.add(photo.id);
                            });
                          },
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.network(
                                  photo.url,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      const Icon(Icons.broken_image),
                                ),
                                if (_selectionMode)
                                  Positioned(
                                    top: 6,
                                    right: 6,
                                    child: Icon(
                                      selected
                                          ? Icons.check_circle
                                          : Icons.radio_button_unchecked,
                                      color: selected
                                          ? Colors.lightBlueAccent
                                          : Colors.white70,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
          if (_isUploading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  margin: const EdgeInsets.symmetric(horizontal: 40),
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Подождите, идет загрузка...',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        const SizedBox(height: 24),
                        LinearProgressIndicator(
                          value: _uploadProgress,
                          minHeight: 12,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        const SizedBox(height: 12),
                        Text('${(_uploadProgress * 100).toStringAsFixed(1)}%'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _isUploading ? null : _pickAndUploadPhotos,
        icon: const Icon(Icons.cloud_upload),
        label: const Text('Загрузить фото'),
      ),
    );
  }
}

