// lib/features/suppliers/data/services/supplier_storage_service.dart

import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Enterprise Cloud Storage Service for Supplier Documents (e.g., BR, VAT, Agreements).
class SupplierStorageService {
  final FirebaseStorage _storage;

  SupplierStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  /// Uploads a supplier document and returns the secure download URL.
  Future<String> uploadDocument({
    required String supplierId,
    required File documentFile,
    required String documentPrefix, // e.g., 'BR', 'VAT_CERT'
  }) async {
    final fileName = '${documentPrefix}_${DateTime.now().millisecondsSinceEpoch}_${documentFile.uri.pathSegments.last}';
    final ref = _storage.ref().child('suppliers/$supplierId/documents/$fileName');

    final uploadTask = await ref.putFile(documentFile);
    return await uploadTask.ref.getDownloadURL();
  }

  /// Permanently deletes a supplier media/document from cloud storage.
  Future<void> deleteMedia(String mediaUrl) async {
    try {
      final ref = _storage.refFromURL(mediaUrl);
      await ref.delete();
    } catch (e) {
      debugPrint('Warning: Failed to delete supplier media at $mediaUrl. $e');
    }
  }
}