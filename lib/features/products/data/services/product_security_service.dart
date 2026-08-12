// lib/features/products/data/services/product_security_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

enum UserRole { admin, manager, staff, readOnly }
enum AuditAction { create, update, delete, archive, restore, sync }

class ProductSecurityService {
  final FirebaseFirestore _firestore;

  ProductSecurityService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  bool canModifyProduct(UserRole role) {
    return role == UserRole.admin || role == UserRole.manager;
  }

  bool canDeleteProduct(UserRole role) {
    return role == UserRole.admin;
  }

  Future<void> logAuditTrail({
    required String productId,
    required String userId,
    required AuditAction action,
    required Map<String, dynamic> changes,
  }) async {
    try {
      await _firestore.collection('product_audit_logs').add({
        'productId': productId,
        'userId': userId,
        'action': action.name,
        'changes': changes,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      // Production ready standard instead of 'print'
      debugPrint('CRITICAL: Failed to write audit log: $e');
    }
  }
}