// lib/features/suppliers/data/services/supplier_firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/supplier_model.dart';
import '../../domain/exceptions/supplier_exception.dart';

/// Handles direct interactions with Firebase Cloud Firestore for Suppliers.
/// Built with offline caching support enabled by default.
class SupplierFirestoreService {
  final FirebaseFirestore _firestore;
  final String _collectionPath = 'suppliers';

  SupplierFirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Pushes a new supplier document to Firestore.
  Future<void> createSupplierDocument(SupplierModel supplier) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(supplier.supplierId)
          .set(supplier.toJson());
    } on FirebaseException catch (e) {
      throw SupplierSyncException('Firestore Create Error: ${e.message}');
    }
  }

  /// Updates an existing supplier document in Firestore.
  Future<void> updateSupplierDocument(SupplierModel supplier) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(supplier.supplierId)
          .update(supplier.toJson());
    } on FirebaseException catch (e) {
      throw SupplierSyncException('Firestore Update Error: ${e.message}');
    }
  }

  /// Realtime Stream of Suppliers for Procurement Dashboards.
  Stream<List<SupplierModel>> getSuppliersStream({String? supplierType}) {
    Query<Map<String, dynamic>> query = _firestore.collection(_collectionPath);

    if (supplierType != null) {
      query = query.where('supplierType', isEqualTo: supplierType);
    }

    return query
        .where('status', isNotEqualTo: 'inactive') // Exclude soft-deleted suppliers by default
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => SupplierModel.fromJson(doc.data()))
        .toList());
  }

  /// Fetches a single supplier document by ID.
  Future<SupplierModel?> getSupplier(String supplierId) async {
    try {
      final doc = await _firestore.collection(_collectionPath).doc(supplierId).get();
      final data = doc.data();
      if (doc.exists && data != null) {
        return SupplierModel.fromJson(data);
      }
      return null;
    } catch (e) {
      throw SupplierException('Failed to fetch supplier: $e');
    }
  }
}