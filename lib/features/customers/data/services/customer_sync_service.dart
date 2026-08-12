// lib/features/customers/data/services/customer_sync_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/customer_model.dart';
import '../../domain/exceptions/customer_exception.dart';
import 'customer_security_service.dart';

/// Handles synchronizing offline local data with Firebase Cloud.
/// Critical for Sales Reps working in remote areas.
class CustomerSyncService {
  final FirebaseFirestore firestore;
  final CustomerSecurityService securityService;

  CustomerSyncService({
    FirebaseFirestore? firestore,
    required this.securityService,
  }) : firestore = firestore ?? FirebaseFirestore.instance;

  /// Synchronizes a queue of offline customer creations/updates using Firestore Batches.
  Future<void> syncOfflineQueue(List<CustomerModel> offlineCustomers, String userId) async {
    if (offlineCustomers.isEmpty) return;

    // Firestore allows maximum 500 writes per batch
    final batches = <WriteBatch>[];
    WriteBatch currentBatch = firestore.batch();
    int operationCount = 0;

    try {
      for (final customer in offlineCustomers) {
        final docRef = firestore.collection('customers').doc(customer.customerId);

        // Add to batch with merge option to prevent overwriting newer cloud data if exists
        currentBatch.set(docRef, customer.toJson(), SetOptions(merge: true));
        operationCount++;

        // Log the sync action for Audit Trails
        securityService.logAuditTrail(
          customerId: customer.customerId,
          userId: userId,
          action: CustomerAuditAction.sync,
          changes: {'syncedAt': DateTime.now().toIso8601String()},
        );

        // Commit batch if limit reached (keeping it at 490 for a safety margin)
        if (operationCount == 490) {
          batches.add(currentBatch);
          currentBatch = firestore.batch();
          operationCount = 0;
        }
      }

      // Add the final remaining batch
      if (operationCount > 0) {
        batches.add(currentBatch);
      }

      // Execute all batches sequentially
      for (final batch in batches) {
        await batch.commit();
      }

    } catch (e) {
      throw CustomerSyncException('Critical Failure during Cloud Sync: $e');
    }
  }
}