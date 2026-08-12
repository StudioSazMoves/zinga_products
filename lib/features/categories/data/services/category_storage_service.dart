import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import '../../domain/models/category_image.dart';

/// Enterprise Firebase Storage Service for Category Media Assets.
/// Handles image and thumbnail uploads with secure path generation.
class CategoryStorageService {
  final FirebaseStorage _storage;

  const CategoryStorageService(this._storage);

  /// Uploads a full-sized category image.
  Future<CategoryImageModel> uploadCategoryImage({
    required String categoryId,
    required Uint8List fileBytes,
    required String fileName,
    String? altText,
  }) async {
    final String storagePath = 'categories/$categoryId/images/$fileName';
    final Reference ref = _storage.ref().child(storagePath);

    // UploadTask ඉවත් කර සෘජුව TaskSnapshot ලබා ගැනීම
    final TaskSnapshot snapshot = await ref.putData(fileBytes);
    final String downloadUrl = await snapshot.ref.getDownloadURL();

    return CategoryImageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      url: downloadUrl,
      altText: altText,
      storagePath: storagePath,
    );
  }

  /// Uploads a compressed category thumbnail.
  Future<CategoryImageModel> uploadCategoryThumbnail({
    required String categoryId,
    required Uint8List fileBytes,
    required String fileName,
    String? altText,
  }) async {
    final String storagePath = 'categories/$categoryId/thumbnails/$fileName';
    final Reference ref = _storage.ref().child(storagePath);

    final TaskSnapshot snapshot = await ref.putData(fileBytes);
    final String downloadUrl = await snapshot.ref.getDownloadURL();

    return CategoryImageModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      url: downloadUrl,
      altText: altText,
      storagePath: storagePath,
    );
  }

  /// Deletes a media asset from Firebase Storage.
  Future<void> deleteMedia(String storagePath) async {
    if (storagePath.isEmpty) return;
    final Reference ref = _storage.ref().child(storagePath);
    await ref.delete();
  }
}