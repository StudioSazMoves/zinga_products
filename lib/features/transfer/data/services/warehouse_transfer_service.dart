// lib/features/transfer/data/services/warehouse_transfer_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class WarehouseTransferService {
  final FirebaseFirestore _firestore;

  WarehouseTransferService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _transfersRef =>
      _firestore.collection('warehouse_transfers');

  Stream<List<Map<String, dynamic>>> streamTransfers() {
    return _transfersRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    });
  }

  Future<void> createTransfer(Map<String, dynamic> transferData) async {
    await _transfersRef.add(transferData);
  }

  Future<void> updateTransfer(String id, Map<String, dynamic> transferData) async {
    await _transfersRef.doc(id).update(transferData);
  }

  Future<void> deleteTransfer(String id) async {
    await _transfersRef.doc(id).delete();
  }
}