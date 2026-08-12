// lib/features/production/data/services/finished_goods_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/finished_goods_model.dart';
import '../../domain/models/production_output_model.dart';
import '../../domain/models/yield_model.dart';

/// Enterprise Service for registering Finished Goods output and Automatic Warehouse Inventory Update.
/// Uses Firestore Transactions for absolute financial and stock accuracy.
class FinishedGoodsService {
  final FirebaseFirestore _firestore;

  FinishedGoodsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Registers production output, calculates yield, logs quality results, and updates warehouse inventory atomically.
  Future<void> registerProductionOutput({
    required ProductionOutputModel output,
    required FinishedGoodsModel finishedGoods,
    required double plannedQuantity,
  }) async {
    final outputRef = _firestore.collection('production_outputs').doc(output.outputId);
    final fgRef = _firestore.collection('finished_goods').doc(finishedGoods.finishedGoodsId);
    final yieldRef = _firestore.collection('production_yields').doc('YIELD_${output.outputId}');

    // Calculate Yield
    final yieldModel = YieldModel.calculate(
      yieldId: 'YIELD_${output.outputId}',
      productionOrderId: output.productionOrderId,
      plannedQuantity: plannedQuantity,
      actualAcceptedQuantity: output.qualityResult.acceptedQuantity,
    );

    try {
      await _firestore.runTransaction((Transaction tx) async {
        // 1. Automatic Warehouse Inventory Update for Accepted Finished Goods
        final stockRef = _firestore
            .collection('warehouses')
            .doc(finishedGoods.warehouseId)
            .collection('stock')
            .doc(finishedGoods.productId);

        final DocumentSnapshot stockSnapshot = await tx.get(stockRef);
        double currentStock = 0.0;

        if (stockSnapshot.exists && stockSnapshot.data() != null) {
          final data = stockSnapshot.data() as Map<String, dynamic>?;
          currentStock = (data?['quantity'] as num?)?.toDouble() ?? 0.0;
        }

        // Add accepted quantity to warehouse stock
        tx.set(stockRef, {
          'productId': finishedGoods.productId,
          'productName': finishedGoods.productName,
          'quantity': currentStock + output.qualityResult.acceptedQuantity,
          'unit': finishedGoods.unit,
          'lastUpdated': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true));

        // 2. Save Finished Goods Batch record
        tx.set(fgRef, finishedGoods.toJson());

        // 3. Save Production Output record
        tx.set(outputRef, output.toJson());

        // 4. Save Yield Analysis record
        tx.set(yieldRef, yieldModel.toJson());
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to register production output and update inventory: ${e.message}');
    }
  }

  /// Retrieves finished goods batch records.
  Future<List<FinishedGoodsModel>> getFinishedGoodsByWarehouse(String warehouseId) async {
    try {
      final QuerySnapshot snapshot = await _firestore
          .collection('finished_goods')
          .where('warehouseId', isEqualTo: warehouseId)
          .get();

      return snapshot.docs
          .map((doc) => FinishedGoodsModel.fromJson(doc.data() as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch finished goods: $e');
    }
  }
}