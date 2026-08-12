// lib/features/suppliers/data/services/supplier_security_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Defines enterprise user roles for Supplier / Procurement Management.
enum SupplierUserRole { admin, procurementManager, procurementOfficer, readOnly }

/// Defines trackable actions for supplier audit trails.
enum SupplierAuditAction { create, update, delete, archive, restore, sync }

/// Enterprise Security Service for Suppliers.
/// Handles Role-Based Access Control (RBAC) and compliance audit logging.
class SupplierSecurityService {
  final FirebaseFirestore _firestore;

  SupplierSecurityService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Checks if the user has permission to create or update suppliers.
  bool canModifySupplier(SupplierUserRole role) {
    return role == SupplierUserRole.admin ||
        role == SupplierUserRole.procurementManager ||
        role == SupplierUserRole.procurementOfficer;
  }

  /// Checks if the user has permission to delete suppliers (Strictly restricted).
  bool canDeleteSupplier(SupplierUserRole role) {
    return role == SupplierUserRole.admin;
  }

  /// Logs critical procurement actions to a secure Firestore collection.
  Future<void> logAuditTrail({
    required String supplierId,
    required String userId,
    required SupplierAuditAction action,
    required Map<String, dynamic> changes,
  }) async {
    try {
      await _firestore.collection('supplier_audit_logs').add({
        'supplierId': supplierId,
        'userId': userId,
        'action': action.name,
        'changes': changes,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint('CRITICAL: Failed to write supplier audit log: $e');
    }
  }
}