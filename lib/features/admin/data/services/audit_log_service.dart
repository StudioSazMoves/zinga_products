// lib/features/admin/data/services/audit_log_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Activity Logs and Audit Trail Monitoring Service.
class AuditLogService {
  final FirebaseFirestore _firestore;

  AuditLogService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Logs a system activity or security event.
  Future<void> logActivity({
    required String action,
    required String entityType,
    required String entityId,
    required String performedBy,
    String notes = '',
  }) async {
    final auditId = 'AUDIT_${DateTime.now().millisecondsSinceEpoch}';
    try {
      await _firestore.collection('audit_trails').doc(auditId).set({
        'auditId': auditId,
        'action': action,
        'entityType': entityType,
        'entityId': entityId,
        'performedBy': performedBy,
        'notes': notes,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to log audit entry: ${e.message}');
    }
  }

  /// Retrieves recent audit logs for security auditing.
  Future<List<Map<String, dynamic>>> getAuditLogs({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('audit_trails')
          .orderBy('timestamp', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) => doc.data()).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to fetch audit logs: ${e.message}');
    }
  }
}