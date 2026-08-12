// lib/features/transfer/data/services/stock_audit_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class StockAuditService {
  final FirebaseFirestore _firestore;

  StockAuditService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _auditRef =>
      _firestore.collection('stock_audit_logs');

  Future<void> logAudit({
    required String action,
    required String entityId,
    required String userId,
    required Map<String, dynamic> details,
    required Transaction transaction,
  }) async {
    final auditData = {
      'action': action,
      'entityId': entityId,
      'userId': userId,
      'details': details,
      'timestamp': DateTime.now().toIso8601String(),
    };
    final docRef = _auditRef.doc();
    transaction.set(docRef, auditData);
  }

  Stream<List<Map<String, dynamic>>> streamAuditLogs() {
    return _auditRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }
}