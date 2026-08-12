// lib/features/transfer/data/services/warehouse_transfer_workflow_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'warehouse_transfer_notification_service.dart';

class WarehouseTransferWorkflowService {
  final FirebaseFirestore _firestore;
  final WarehouseTransferNotificationService _notificationService;

  WarehouseTransferWorkflowService({
    FirebaseFirestore? firestore,
    WarehouseTransferNotificationService? notificationService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _notificationService = notificationService ?? WarehouseTransferNotificationService();

  Future<void> submitTransfer({
    required String transferId,
    required String userId,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final transferRef = _firestore.collection('warehouse_transfers').doc(transferId);
      final transferSnapshot = await transaction.get(transferRef);

      if (!transferSnapshot.exists) {
        throw Exception('Warehouse transfer record not found.');
      }

      final transferData = transferSnapshot.data()!;
      final status = transferData['status']?.toString() ?? 'Draft';

      if (status != 'Draft') {
        throw Exception('Only draft transfers can be submitted for approval.');
      }

      final String transferNumber = transferData['id'] ?? transferId;

      transaction.update(transferRef, {
        'status': 'Pending Approval',
        'submittedAt': DateTime.now().toIso8601String(),
        'submittedBy': userId,
      });

      final timelineRef = _firestore.collection('transfer_timelines').doc();
      transaction.set(timelineRef, {
        'transferNumber': transferNumber,
        'status': 'Submitted',
        'userId': userId,
        'remarks': 'Transfer submitted for approval workflow.',
        'timestamp': DateTime.now().toIso8601String(),
      });

      await _notificationService.sendNotification(
        transferNumber: transferNumber,
        title: 'Transfer Submitted',
        body: 'Transfer $transferNumber has been submitted for management review.',
        recipientRole: 'Manager',
        transaction: transaction,
      );
    });
  }
}