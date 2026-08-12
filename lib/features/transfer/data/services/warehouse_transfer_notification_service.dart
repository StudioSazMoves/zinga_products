// lib/features/transfer/data/services/warehouse_transfer_notification_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class WarehouseTransferNotificationService {
  final FirebaseFirestore _firestore;

  WarehouseTransferNotificationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _notificationsRef =>
      _firestore.collection('transfer_notifications');

  Future<void> sendNotification({
    required String transferNumber,
    required String title,
    required String body,
    required String recipientRole,
    required Transaction transaction,
  }) async {
    final notificationData = {
      'transferNumber': transferNumber,
      'title': title,
      'body': body,
      'recipientRole': recipientRole,
      'isRead': false,
      'timestamp': DateTime.now().toIso8601String(),
    };
    final docRef = _notificationsRef.doc();
    transaction.set(docRef, notificationData);
  }

  Stream<List<Map<String, dynamic>>> streamNotifications() {
    return _notificationsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }
}