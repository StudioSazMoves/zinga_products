// lib/features/transfer/data/services/stock_movement_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zinga_products/features/transfer/domain/models/stock_movement_model.dart';

class StockMovementService {
  final FirebaseFirestore _firestore;

  StockMovementService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _movementsRef =>
      _firestore.collection('stock_movements');

  Future<void> recordMovement(StockMovementModel movement, Transaction transaction) async {
    final docRef = _movementsRef.doc();
    transaction.set(docRef, movement.toJson());
  }

  Stream<List<StockMovementModel>> streamMovements() {
    return _movementsRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return StockMovementModel.fromJson(data);
      }).toList();
    });
  }
}