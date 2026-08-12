// lib/features/customers/data/services/customer_security_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Defines enterprise roles specifically for Customer Management.
enum CustomerUserRole { admin, manager, salesRep, readOnly }

/// Defines trackable actions for the audit trail.
enum CustomerAuditAction { create, update, delete, archive, restore, sync }

/// Enterprise Security Service for Customers.
/// Handles Role-Based Access Control (RBAC) and strict Audit Logging.
class CustomerSecurityService {
  final FirebaseFirestore _firestore;

  CustomerSecurityService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Checks if the current user has permission to create or update customers.
  bool canModifyCustomer(CustomerUserRole role) {
    return role == CustomerUserRole.admin ||
        role == CustomerUserRole.manager ||
        role == CustomerUserRole.salesRep;
  }

  /// Checks if the current user has permission to delete/archive customers.
  bool canDeleteCustomer(CustomerUserRole role) {
    return role == CustomerUserRole.admin; // Strict: Only admins can delete
  }

  /// Logs every critical action to a secure Firestore collection for compliance.
  Future<void> logAuditTrail({
    required String customerId,
    required String userId,
    required CustomerAuditAction action,
    required Map<String, dynamic> changes,
  }) async {
    try {
      await _firestore.collection('customer_audit_logs').add({
        'customerId': customerId,
        'userId': userId,
        'action': action.name,
        'changes': changes,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Production ready standard instead of 'print'
      debugPrint('CRITICAL: Failed to write customer audit log: $e');
    }
  }
}