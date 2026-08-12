// lib/features/transfer/data/services/warehouse_transfer_history_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class WarehouseTransferHistoryService {
  final FirebaseFirestore _firestore;

  WarehouseTransferHistoryService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _historyRef =>
      _firestore.collection('warehouse_transfer_history');

  Future<void> logTransferHistory(Map<String, dynamic> historyData, Transaction transaction) async {
    final docRef = _historyRef.doc();
    transaction.set(docRef, historyData);
  }

  Stream<List<Map<String, dynamic>>> streamHistory() {
    return _historyRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }
}