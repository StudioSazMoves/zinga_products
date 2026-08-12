// lib/features/products/data/services/product_storage_service.dart

import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import '../../domain/models/media/product_document_model.dart';
import '../../domain/models/media/product_image_model.dart';

class ProductStorageService {
  final FirebaseStorage _storage;

  ProductStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  Future<ProductImageModel> uploadImage({
    required String productId,
    required File imageFile,
    required bool isMain,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${imageFile.uri.pathSegments.last}';
    final ref = _storage.ref().child('products/$productId/images/$fileName');

    final uploadTask = await ref.putFile(imageFile);
    final downloadUrl = await uploadTask.ref.getDownloadURL();

    return ProductImageModel(
      imageId: fileName,
      url: downloadUrl,
      thumbnailUrl: downloadUrl,
      isMain: isMain,
    );
  }

  Future<ProductDocumentModel> uploadDocument({
    required String productId,
    required File documentFile,
    required String title,
    required DocumentType type,
  }) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_${documentFile.uri.pathSegments.last}';
    final extension = fileName.split('.').last;
    final ref = _storage.ref().child('products/$productId/documents/$fileName');

    final uploadTask = await ref.putFile(documentFile);
    final downloadUrl = await uploadTask.ref.getDownloadURL();

    return ProductDocumentModel(
      documentId: fileName,
      url: downloadUrl,
      title: title,
      type: type,
      fileExtension: extension,
      fileSizeKb: (documentFile.lengthSync() / 1024).round(),
    );
  }

  Future<void> deleteMedia(String mediaPath) async {
    try {
      final ref = _storage.refFromURL(mediaPath);
      await ref.delete();
    } catch (e) {
      // Production ready standard instead of 'print'
      debugPrint('Warning: Failed to delete media at $mediaPath. $e');
    }
  }
}