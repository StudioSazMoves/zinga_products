// lib/features/products/data/services/product_sync_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/product_model.dart';
import '../../domain/exceptions/product_exception.dart';
import 'product_security_service.dart';

class ProductSyncService {
  final FirebaseFirestore firestore;
  final ProductSecurityService securityService;

  ProductSyncService({
    FirebaseFirestore? firestore,
    required this.securityService, // Fixed initializing formal
  }) : firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> syncOfflineQueue(List<ProductModel> offlineProducts, String userId) async {
    if (offlineProducts.isEmpty) return;

    final batches = <WriteBatch>[];
    WriteBatch currentBatch = firestore.batch();
    int operationCount = 0;

    try {
      for (final product in offlineProducts) {
        final docRef = firestore.collection('products').doc(product.productId);

        currentBatch.set(docRef, product.toJson(), SetOptions(merge: true));
        operationCount++;

        securityService.logAuditTrail(
          productId: product.productId,
          userId: userId,
          action: AuditAction.sync,
          changes: {'syncedAt': DateTime.now().toIso8601String()},
        );

        if (operationCount == 490) {
          batches.add(currentBatch);
          currentBatch = firestore.batch();
          operationCount = 0;
        }
      }

      if (operationCount > 0) {
        batches.add(currentBatch);
      }

      for (final batch in batches) {
        await batch.commit();
      }

    } catch (e) {
      throw ProductSyncException('Critical Failure during Cloud Sync: $e');
    }
  }
}