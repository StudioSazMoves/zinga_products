// lib/features/customers/data/services/customer_storage_service.dart

import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

/// Enterprise Cloud Storage Service for Customer Documents (e.g., BR, NIC, VAT Certificates).
class CustomerStorageService {
  final FirebaseStorage _storage;

  CustomerStorageService({FirebaseStorage? storage})
      : _storage = storage ?? FirebaseStorage.instance;

  /// Uploads a customer document and returns the secure download URL.
  Future<String> uploadDocument({
    required String customerId,
    required File documentFile,
    required String documentPrefix, // e.g., 'NIC', 'BR_COPY'
  }) async {
    final fileName = '${documentPrefix}_${DateTime.now().millisecondsSinceEpoch}_${documentFile.uri.pathSegments.last}';
    final ref = _storage.ref().child('customers/$customerId/documents/$fileName');

    final uploadTask = await ref.putFile(documentFile);
    final downloadUrl = await uploadTask.ref.getDownloadURL();

    return downloadUrl;
  }

  /// Uploads a customer profile image.
  Future<String> uploadProfileImage({
    required String customerId,
    required File imageFile,
  }) async {
    final fileName = 'PROFILE_${DateTime.now().millisecondsSinceEpoch}_${imageFile.uri.pathSegments.last}';
    final ref = _storage.ref().child('customers/$customerId/images/$fileName');

    final uploadTask = await ref.putFile(imageFile);
    return await uploadTask.ref.getDownloadURL();
  }

  /// Permanently deletes a file from cloud storage.
  Future<void> deleteMedia(String mediaUrl) async {
    try {
      final ref = _storage.refFromURL(mediaUrl);
      await ref.delete();
    } catch (e) {
      // Production ready standard instead of 'print'
      debugPrint('Warning: Failed to delete media at $mediaUrl. $e');
    }
  }
}