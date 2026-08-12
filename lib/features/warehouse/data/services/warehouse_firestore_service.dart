import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/warehouse_model.dart';

/// Enterprise Firestore Service for Warehouse Module.
/// Handles Cloud Database interactions securely.
class WarehouseFirestoreService {
  final FirebaseFirestore _firestore;
  static const String _collection = 'warehouses';
  static const String _auditCollection = 'warehouse_audit_logs';

  WarehouseFirestoreService(this._firestore);

  // ==========================================
  // CRUD OPERATIONS
  // ==========================================

  Future<void> createWarehouse(WarehouseModel warehouse) async {
    await _firestore.collection(_collection).doc(warehouse.id).set(warehouse.toJson());
  }

  Future<void> updateWarehouse(WarehouseModel warehouse) async {
    await _firestore.collection(_collection).doc(warehouse.id).update(warehouse.toJson());
  }

  Future<void> deleteWarehouse(String id) async {
    await _firestore.collection(_collection).doc(id).delete();
  }

  Future<WarehouseModel?> getWarehouseById(String id) async {
    final doc = await _firestore.collection(_collection).doc(id).get();
    if (doc.exists && doc.data() != null) {
      return WarehouseModel.fromJson(doc.data()!);
    }
    return null;
  }

  Future<List<WarehouseModel>> getAllWarehouses() async {
    final snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.map((doc) => WarehouseModel.fromJson(doc.data())).toList();
  }

  // ==========================================
  // REAL-TIME UPDATES
  // ==========================================

  /// Listens to live changes in the warehouse collection.
  Stream<List<WarehouseModel>> streamWarehouses() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => WarehouseModel.fromJson(doc.data())).toList();
    });
  }

  // ==========================================
  // AUDIT LOGS
  // ==========================================

  /// Enterprise Audit Trail: Logs every action performed on warehouses.
  Future<void> logAuditAction({
    required String action,
    required String warehouseId,
    required String performedBy,
  }) async {
    await _firestore.collection(_auditCollection).add({
      'action': action,
      'warehouseId': warehouseId,
      'performedBy': performedBy,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}