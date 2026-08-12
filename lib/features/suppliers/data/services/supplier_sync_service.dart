// lib/features/suppliers/data/services/supplier_sync_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/supplier_model.dart';
import '../../domain/exceptions/supplier_exception.dart';
import 'supplier_security_service.dart';

/// Handles synchronization of offline local supplier data with Firebase Cloud.
class SupplierSyncService {
  final FirebaseFirestore firestore;
  final SupplierSecurityService securityService;

  SupplierSyncService({
    FirebaseFirestore? firestore,
    required this.securityService,
  }) : firestore = firestore ?? FirebaseFirestore.instance;

  /// Synchronizes a queue of offline supplier modifications using Firestore Batches.
  Future<void> syncOfflineQueue(List<SupplierModel> offlineSuppliers, String userId) async {
    if (offlineSuppliers.isEmpty) return;

    final batches = <WriteBatch>[];
    WriteBatch currentBatch = firestore.batch();
    int operationCount = 0;

    try {
      for (final supplier in offlineSuppliers) {
        final docRef = firestore.collection('suppliers').doc(supplier.supplierId);

        currentBatch.set(docRef, supplier.toJson(), SetOptions(merge: true));
        operationCount++;

        // Log sync action for audit trails
        securityService.logAuditTrail(
          supplierId: supplier.supplierId,
          userId: userId,
          action: SupplierAuditAction.sync,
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
      throw SupplierSyncException('Critical Failure during Supplier Cloud Sync: $e');
    }
  }
}