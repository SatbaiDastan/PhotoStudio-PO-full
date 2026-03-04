import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:file_picker/file_picker.dart';
import '../models/gallery_model.dart';
import '../models/photo_model.dart';
import '../models/public_feedback_model.dart';
import 'api_service.dart';

class GalleryService {
  final ApiService _apiService = ApiService();

  Future<List<GalleryModel>> getGalleries() async {
    try {
      final response = await _apiService.get('/galleries');
      final data = response.data['data'] as List;
      return data.map((json) => GalleryModel.fromJson(json)).toList();
    } catch (e) {
      print('Ошибка при получении галерей: $e');
      throw Exception('Не удалось загрузить галереи');
    }
  }

  Future<GalleryModel> createGallery(String title, String? description) async {
    try {
      final response = await _apiService.post('/galleries', data: {
        'title': title,
        'description': description,
      });
      return GalleryModel.fromJson(response.data['data']);
    } catch (e) {
      print('Ошибка при создании галереи: $e');
      throw Exception('Не удалось создать галерею');
    }
  }

  Future<GalleryModel> updateGallery(
    String galleryId, {
    String? title,
    String? description,
    String? coverStyleDesktop,
    String? coverStyleMobile,
    String? photoSpacing,
    String? typography,
    String? colorScheme,
    String? titleSize,
    String? desktopLayout,
    String? mobileLayout,
    String? menuIconsStyle,
  }) async {
    try {
      final data = <String, dynamic>{};
      if (title != null) data['title'] = title;
      if (description != null) data['description'] = description;
      if (coverStyleDesktop != null)
        data['coverStyleDesktop'] = coverStyleDesktop;
      if (coverStyleMobile != null) data['coverStyleMobile'] = coverStyleMobile;
      if (photoSpacing != null) data['photoSpacing'] = photoSpacing;
      if (typography != null) data['typography'] = typography;
      if (colorScheme != null) data['colorScheme'] = colorScheme;
      if (titleSize != null) data['titleSize'] = titleSize;
      if (desktopLayout != null) data['desktopLayout'] = desktopLayout;
      if (mobileLayout != null) data['mobileLayout'] = mobileLayout;
      if (menuIconsStyle != null) data['menuIconsStyle'] = menuIconsStyle;

      final response =
          await _apiService.put('/galleries/$galleryId', data: data);
      return GalleryModel.fromJson(response.data['data']);
    } catch (e) {
      print('Ошибка при обновлении галереи: $e');
      throw Exception('Не удалось обновить галерею');
    }
  }

  Future<List<PhotoModel>> getGalleryPhotos(String galleryId) async {
    try {
      final response = await _apiService.get('/galleries/$galleryId/photos');
      final data = response.data['data'] as List;
      return data.map((json) => PhotoModel.fromJson(json)).toList();
    } catch (e) {
      print('Ошибка при получении фотографий: $e');
      throw Exception('Не удалось загрузить фотографии');
    }
  }

  Future<void> deletePhoto(String photoId) async {
    try {
      await _apiService.delete('/galleries/photos/$photoId');
    } catch (e) {
      print('Ошибка при удалении фотографии: $e');
      throw Exception('Не удалось удалить фотографию');
    }
  }

  Future<void> deleteGallery(String galleryId) async {
    try {
      await _apiService.delete('/galleries/$galleryId');
    } catch (e) {
      print('Ошибка при удалении галереи: $e');
      throw Exception('Не удалось удалить галерею');
    }
  }

  Future<Set<String>> getPublicFavorites({
    required String galleryId,
    required String clientToken,
  }) async {
    try {
      final response = await _apiService.get(
        '/galleries/public/$galleryId/favorites?clientToken=$clientToken',
      );
      final ids = (response.data['favoritePhotoIds'] as List).cast<String>();
      return ids.toSet();
    } catch (e) {
      print('Ошибка получения избранного: $e');
      return <String>{};
    }
  }

  Future<bool> togglePublicFavorite({
    required String galleryId,
    required String photoId,
    required String clientToken,
  }) async {
    try {
      final response = await _apiService.post(
        '/galleries/public/$galleryId/favorites',
        data: {'photoId': photoId, 'clientToken': clientToken},
      );
      return response.data['isFavorite'] == true;
    } catch (e) {
      print('Ошибка переключения избранного: $e');
      rethrow;
    }
  }

  Future<void> sendPublicFeedback({
    required String galleryId,
    required String message,
    String clientName = '',
    String target = 'photographer',
  }) async {
    try {
      await _apiService.post(
        '/galleries/public/$galleryId/feedback',
        data: {
          'message': message,
          'clientName': clientName,
          'target': target,
        },
      );
    } catch (e) {
      print('Ошибка отправки отзыва: $e');
      rethrow;
    }
  }

  Future<List<PublicFeedbackModel>> getPhotographerPublicFeedback() async {
    try {
      final response =
          await _apiService.get('/galleries/feedback/photographer');
      final data = (response.data['data'] as List?) ?? const [];
      return data.map((e) => PublicFeedbackModel.fromJson(e)).toList();
    } catch (e) {
      print('Ошибка получения отзывов фотографа: $e');
      return [];
    }
  }

  Future<List<PublicFeedbackModel>> getAdminPublicFeedback() async {
    try {
      final response = await _apiService.get('/galleries/feedback/admin');
      final data = (response.data['data'] as List?) ?? const [];
      return data.map((e) => PublicFeedbackModel.fromJson(e)).toList();
    } catch (e) {
      print('Ошибка получения отзывов админа: $e');
      return [];
    }
  }

  // Загрузка фотографий с прогресс-баром
  Future<void> uploadPhotos({
    required String galleryId,
    required List<PlatformFile>
        files, // List of PlatformFile to support Web and Mobile
    required Function(int sent, int total) onProgress,
  }) async {
    try {
      FormData formData = FormData();

      for (PlatformFile file in files) {
        if (kIsWeb) {
          formData.files.add(MapEntry(
            'photos',
            MultipartFile.fromBytes(file.bytes!, filename: file.name),
          ));
        } else {
          formData.files.add(MapEntry(
            'photos',
            await MultipartFile.fromFile(file.path!, filename: file.name),
          ));
        }
      }

      await _apiService
          .post(
            '/galleries/$galleryId/photos',
            data: formData,
            onSendProgress: onProgress,
          )
          .timeout(const Duration(
              minutes: 10)); // Для больших фоток ставим большой таймаут
    } catch (e) {
      print('Ошибка при загрузке фотографий: $e');
      throw Exception('Не удалось загрузить фотографии');
    }
  }
}
