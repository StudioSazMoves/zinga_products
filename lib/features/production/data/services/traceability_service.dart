// lib/features/production/data/services/traceability_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/batch_history_model.dart';
import '../../domain/models/lot_tracking_model.dart';
import '../../domain/models/production_batch_model.dart';


/// Enterprise Traceability Service supporting Raw Material Traceability, Finished Goods Traceability, Recall Support, and FIFO/FEFO algorithms.
class TraceabilityService {
  final FirebaseFirestore _firestore;

  TraceabilityService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Registers raw material lot with full traceability metadata.
  Future<void> registerLot(LotTrackingModel lot) async {
    try {
      await _firestore.collection('lot_tracking').doc(lot.lotId).set(lot.toJson());
    } on FirebaseException catch (e) {
      throw Exception('Failed to register lot: ${e.message}');
    }
  }

  /// Registers a production batch and records its audit trail.
  Future<void> registerBatch(ProductionBatchModel batch, String performedBy) async {
    final batchRef = _firestore.collection('production_batches').doc(batch.batchId);
    final historyRef = _firestore.collection('batch_history').doc('HIST_${batch.batchId}_${DateTime.now().millisecondsSinceEpoch}');

    final history = BatchHistoryModel(
      historyId: historyRef.id,
      batchNumber: batch.batchNumber,
      action: 'Batch Created',
      performedBy: performedBy,
      notes: 'Initial production batch registration.',
      timestamp: DateTime.now(),
    );

    try {
      await _firestore.runTransaction((Transaction tx) async {
        tx.set(batchRef, batch.toJson());
        tx.set(historyRef, history.toJson());
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to register batch: ${e.message}');
    }
  }

  /// Supports product recalls by flagging a batch and updating status.
  Future<void> executeRecall({
    required String batchNumber,
    required String reason,
    required String executedBy,
  }) async {
    try {
      final querySnapshot = await _firestore
          .collection('production_batches')
          .where('batchNumber', isEqualTo: batchNumber)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception('Batch number $batchNumber not found for recall.');
      }

      final docRef = querySnapshot.docs.first.reference;
      final historyRef = _firestore.collection('batch_history').doc('RECALL_${DateTime.now().millisecondsSinceEpoch}');

      final history = BatchHistoryModel(
        historyId: historyRef.id,
        batchNumber: batchNumber,
        action: 'Recalled',
        performedBy: executedBy,
        notes: reason,
        timestamp: DateTime.now(),
      );

      await _firestore.runTransaction((Transaction tx) async {
        tx.update(docRef, {'status': 'Recalled'});
        tx.set(historyRef, history.toJson());
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to execute batch recall: ${e.message}');
    }
  }

  /// Retrieves available lots sorted by FEFO (First Expired, First Out) safely in-memory.
  Future<List<LotTrackingModel>> getAvailableLotsFEFO(String materialId) async {
    try {
      final snapshot = await _firestore
          .collection('lot_tracking')
          .where('materialId', isEqualTo: materialId)
          .get();

      final lots = snapshot.docs
          .map((doc) => LotTrackingModel.fromJson(doc.data()))
          .where((lot) => lot.remainingQuantity > 0 && !lot.isExpired)
          .toList();

      // Sort in-memory by expiryDate ascending (FEFO)
      lots.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));
      return lots;
    } catch (e) {
      throw Exception('Failed to fetch FEFO lots: $e');
    }
  }

  /// Retrieves available lots sorted by FIFO (First In, First Out) safely in-memory.
  Future<List<LotTrackingModel>> getAvailableLotsFIFO(String materialId) async {
    try {
      final snapshot = await _firestore
          .collection('lot_tracking')
          .where('materialId', isEqualTo: materialId)
          .get();

      final lots = snapshot.docs
          .map((doc) => LotTrackingModel.fromJson(doc.data()))
          .where((lot) => lot.remainingQuantity > 0 && !lot.isExpired)
          .toList();

      // Sort in-memory by receivedDate ascending (FIFO)
      lots.sort((a, b) => a.receivedDate.compareTo(b.receivedDate));
      return lots;
    } catch (e) {
      throw Exception('Failed to fetch FIFO lots: $e');
    }
  }
}