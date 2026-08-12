// lib/features/transfer/data/services/warehouse_transfer_approval_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'warehouse_transfer_notification_service.dart';

class WarehouseTransferApprovalService {
  final FirebaseFirestore _firestore;
  final WarehouseTransferNotificationService _notificationService;

  WarehouseTransferApprovalService({
    FirebaseFirestore? firestore,
    WarehouseTransferNotificationService? notificationService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _notificationService = notificationService ?? WarehouseTransferNotificationService();

  Future<void> approveTransfer({
    required String transferId,
    required String userId,
    required String userRole,
    required String remarks,
  }) async {
    // Role-based security validation
    if (userRole != 'Manager' && userRole != 'Admin') {
      throw Exception('Unauthorized: Only Managers and Admins can approve transfers.');
    }

    await _firestore.runTransaction((transaction) async {
      final transferRef = _firestore.collection('warehouse_transfers').doc(transferId);
      final transferSnapshot = await transaction.get(transferRef);

      if (!transferSnapshot.exists) {
        throw Exception('Warehouse transfer record not found.');
      }

      final transferData = transferSnapshot.data()!;
      final String creatorId = transferData['creatorId'] ?? transferData['creator'] ?? '';
      final String status = transferData['status']?.toString() ?? 'Draft';

      // Creator self-approval restriction
      if (creatorId == userId) {
        throw Exception('Conflict of interest: Creator cannot approve their own transfer.');
      }

      if (status == 'Completed' || status == 'Approved') {
        throw Exception('Transfer is already processed and immutable.');
      }

      if (status == 'Rejected') {
        throw Exception('Rejected transfers cannot be approved.');
      }

      final String transferNumber = transferData['id'] ?? transferId;

      // Update Transfer Status
      transaction.update(transferRef, {
        'status': 'Approved',
        'approvedBy': userId,
        'approvedDate': DateTime.now().toIso8601String(),
        'approvalRemarks': remarks,
      });

      // Record Timeline / Activity Log
      final timelineRef = _firestore.collection('transfer_timelines').doc();
      transaction.set(timelineRef, {
        'transferNumber': transferNumber,
        'status': 'Approved',
        'userId': userId,
        'remarks': remarks,
        'timestamp': DateTime.now().toIso8601String(),
      });

      // Send Notification
      await _notificationService.sendNotification(
        transferNumber: transferNumber,
        title: 'Transfer Approved',
        body: 'Transfer $transferNumber has been approved by $userId. Remarks: $remarks',
        recipientRole: 'InventoryStaff',
        transaction: transaction,
      );
    });
  }

  Future<void> rejectTransfer({
    required String transferId,
    required String userId,
    required String userRole,
    required String remarks,
  }) async {
    if (userRole != 'Manager' && userRole != 'Admin') {
      throw Exception('Unauthorized: Only Managers and Admins can reject transfers.');
    }

    await _firestore.runTransaction((transaction) async {
      final transferRef = _firestore.collection('warehouse_transfers').doc(transferId);
      final transferSnapshot = await transaction.get(transferRef);

      if (!transferSnapshot.exists) {
        throw Exception('Warehouse transfer record not found.');
      }

      final transferData = transferSnapshot.data()!;
      final String status = transferData['status']?.toString() ?? 'Draft';

      if (status == 'Completed') {
        throw Exception('Completed transfers are read-only and cannot be rejected.');
      }

      final String transferNumber = transferData['id'] ?? transferId;

      transaction.update(transferRef, {
        'status': 'Rejected',
        'rejectedBy': userId,
        'rejectedDate': DateTime.now().toIso8601String(),
        'rejectionRemarks': remarks,
      });

      final timelineRef = _firestore.collection('transfer_timelines').doc();
      transaction.set(timelineRef, {
        'transferNumber': transferNumber,
        'status': 'Rejected',
        'userId': userId,
        'remarks': remarks,
        'timestamp': DateTime.now().toIso8601String(),
      });

      await _notificationService.sendNotification(
        transferNumber: transferNumber,
        title: 'Transfer Rejected',
        body: 'Transfer $transferNumber was rejected by $userId. Reason: $remarks',
        recipientRole: 'Creator',
        transaction: transaction,
      );
    });
  }
}