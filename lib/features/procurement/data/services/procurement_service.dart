// lib/features/procurement/data/services/procurement_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/supplier_model.dart';
import '../../domain/models/purchase_order_model.dart';

/// Enterprise Procurement & Supplier Lifecycle Service.
class ProcurementService {
  final FirebaseFirestore _firestore;

  ProcurementService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Registers or updates a supplier profile.
  Future<void> saveSupplier(SupplierModel supplier) async {
    try {
      await _firestore.collection('suppliers').doc(supplier.supplierId).set(
        supplier.toJson(),
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      throw Exception('Failed to save supplier profile: ${e.message}');
    }
  }

  /// Fetches all enterprise suppliers.
  Future<List<SupplierModel>> getSuppliers() async {
    try {
      final snapshot = await _firestore.collection('suppliers').get();
      return snapshot.docs.map((doc) => SupplierModel.fromJson(doc.data())).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to fetch suppliers: ${e.message}');
    }
  }

  /// Creates or updates a Purchase Order (PO).
  Future<void> savePurchaseOrder(PurchaseOrderModel po) async {
    try {
      await _firestore.collection('purchase_orders').doc(po.poId).set(po.toJson());
    } on FirebaseException catch (e) {
      throw Exception('Failed to save purchase order: ${e.message}');
    }
  }

  /// Retrieves all purchase orders.
  Future<List<PurchaseOrderModel>> getPurchaseOrders() async {
    try {
      final snapshot = await _firestore
          .collection('purchase_orders')
          .orderBy('orderDate', descending: true)
          .get();
      return snapshot.docs.map((doc) => PurchaseOrderModel.fromJson(doc.data())).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to fetch purchase orders: ${e.message}');
    }
  }

  /// Receives goods against a Purchase Order, updating stock and PO status safely.
  Future<void> receivePurchaseOrder({
    required String poId,
    required String warehouseId,
    required String receivedBy,
  }) async {
    final poRef = _firestore.collection('purchase_orders').doc(poId);

    try {
      await _firestore.runTransaction((tx) async {
        // 1. ALL READS MUST HAPPEN FIRST
        final poDoc = await tx.get(poRef);
        if (!poDoc.exists) {
          throw Exception('Purchase Order not found.');
        }

        final po = PurchaseOrderModel.fromJson(poDoc.data()!);
        if (po.status == 'Received' || po.status == 'Closed') {
          throw Exception('Purchase Order is already fully received or closed.');
        }

        // Build stock references and execute reads sequentially to satisfy transaction rules
        final List<Map<String, dynamic>> processedItems = [];

        for (final line in po.lines) {
          final stockRef = _firestore
              .collection('warehouse_stocks')
              .doc('${warehouseId}_${line.itemId}');

          final stockDoc = await tx.get(stockRef);

          processedItems.add({
            'ref': stockRef,
            'line': line,
            'doc': stockDoc,
          });
        }

        // 2. ALL WRITES HAPPEN AFTER ALL READS ARE COMPLETE
        tx.update(poRef, {
          'status': 'Received',
        });

        for (final item in processedItems) {
          final stockRef = item['ref'] as DocumentReference;
          final line = item['line'] as PurchaseOrderLineModel;
          final stockDoc = item['doc'] as DocumentSnapshot;

          double currentQty = 0.0;
          if (stockDoc.exists && stockDoc.data() != null) {
            final data = stockDoc.data() as Map<String, dynamic>?;
            currentQty = (data?['quantity'] as num?)?.toDouble() ?? 0.0;
          }

          tx.set(
            stockRef,
            {
              'warehouseId': warehouseId,
              'itemId': line.itemId,
              'itemName': line.itemName,
              'quantity': currentQty + line.orderedQuantity,
              'lastUpdated': FieldValue.serverTimestamp(),
            },
            SetOptions(merge: true),
          );
        }

        // Record audit trail
        final auditId = 'AUDIT_PO_${DateTime.now().millisecondsSinceEpoch}';
        final auditRef = _firestore.collection('audit_trails').doc(auditId);
        tx.set(auditRef, {
          'auditId': auditId,
          'action': 'RECEIVE_PURCHASE_ORDER',
          'entityType': 'PURCHASE_ORDER',
          'entityId': poId,
          'performedBy': receivedBy,
          'timestamp': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to process goods receipt (Firebase): ${e.message}');
    } catch (e) {
      throw Exception('Failed to process goods receipt: $e');
    }
  }
}