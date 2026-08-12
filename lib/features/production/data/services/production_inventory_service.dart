// lib/features/production/data/services/production_inventory_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/material_issue_model.dart';
import '../../domain/models/material_return_model.dart';

/// Enterprise Inventory Service for Automatic Stock Deductions, Issues, and Returns during Production.
/// Uses Firestore Transactions for absolute data consistency.
class ProductionInventoryService {
  final FirebaseFirestore _firestore;

  ProductionInventoryService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Issues materials from warehouse inventory and records the transaction atomically.
  Future<void> issueMaterials(MaterialIssueModel issue) async {
    final issueRef = _firestore.collection('material_issues').doc(issue.issueId);

    try {
      await _firestore.runTransaction((tx) async {
        // 1. Process automatic stock deduction for each raw material in warehouse
        for (final item in issue.items) {
          final stockRef = _firestore
              .collection('warehouses')
              .doc(issue.warehouseId)
              .collection('stock')
              .doc(item.rawMaterialId);

          final stockSnapshot = await tx.get(stockRef);
          double currentStock = 0.0;

          if (stockSnapshot.exists && stockSnapshot.data() != null) {
            currentStock = (stockSnapshot.data()!['quantity'] as num?)?.toDouble() ?? 0.0;
          }

          final requiredTotal = item.quantityIssued;
          if (currentStock < requiredTotal) {
            throw Exception('Insufficient stock for raw material: ${item.materialName}. Available: $currentStock, Required: $requiredTotal');
          }

          // Deduct stock
          tx.set(stockRef, {'quantity': currentStock - requiredTotal}, SetOptions(merge: true));
        }

        // 2. Save Material Issue record
        tx.set(issueRef, issue.toJson());
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to issue materials: ${e.message}');
    }
  }

  /// Processes returned materials from the production floor back to warehouse inventory.
  Future<void> returnMaterials(MaterialReturnModel returnModel) async {
    final returnRef = _firestore.collection('material_returns').doc(returnModel.returnId);

    try {
      await _firestore.runTransaction((tx) async {
        // 1. Return undamaged stock back to inventory warehouse
        for (final item in returnModel.items) {
          if (!item.isDamaged) {
            final stockRef = _firestore
                .collection('warehouses')
                .doc(returnModel.warehouseId)
                .collection('stock')
                .doc(item.rawMaterialId);

            final stockSnapshot = await tx.get(stockRef);
            double currentStock = 0.0;

            if (stockSnapshot.exists && stockSnapshot.data() != null) {
              currentStock = (stockSnapshot.data()!['quantity'] as num?)?.toDouble() ?? 0.0;
            }

            // Add back stock
            tx.set(stockRef, {'quantity': currentStock + item.quantityReturned}, SetOptions(merge: true));
          } else {
            // Log damaged returned materials into a scrap/damaged inventory collection
            final scrapRef = _firestore.collection('damaged_inventory').doc('SCRAP_${DateTime.now().millisecondsSinceEpoch}_${item.rawMaterialId}');
            tx.set(scrapRef, {
              'rawMaterialId': item.rawMaterialId,
              'materialName': item.materialName,
              'quantity': item.quantityReturned,
              'reason': item.reason,
              'timestamp': DateTime.now().toIso8601String(),
            });
          }
        }

        // 2. Save Material Return record
        tx.set(returnRef, returnModel.toJson());
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to process material returns: ${e.message}');
    }
  }
}