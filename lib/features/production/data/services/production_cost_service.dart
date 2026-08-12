// lib/features/production/data/services/production_cost_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Cost Accounting Service calculating material costs, labour costs, and total production cost.
class ProductionCostService {
  final FirebaseFirestore _firestore;

  ProductionCostService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Calculates and records total production cost including material and labour inputs.
  Future<void> calculateAndSaveBatchCost({
    required String productionOrderId,
    required double materialCost,
    required double labourCost,
    required double overheadCost,
    required String calculatedBy,
  }) async {
    final totalCost = materialCost + labourCost + overheadCost;
    final costRecordId = 'COST_$productionOrderId';

    try {
      await _firestore.collection('production_costs').doc(costRecordId).set({
        'productionOrderId': productionOrderId,
        'materialCost': materialCost,
        'labourCost': labourCost,
        'overheadCost': overheadCost,
        'totalCost': totalCost,
        'calculatedBy': calculatedBy,
        'calculatedDate': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to record production cost: ${e.message}');
    }
  }

  /// Retrieves cost breakdown for a specific production order.
  Future<Map<String, dynamic>> getBatchCostBreakdown(String productionOrderId) async {
    try {
      final doc = await _firestore.collection('production_costs').doc('COST_$productionOrderId').get();
      if (!doc.exists || doc.data() == null) {
        throw Exception('Cost record not found for production order: $productionOrderId');
      }
      return doc.data()!;
    } catch (e) {
      throw Exception('Failed to fetch batch cost breakdown: $e');
    }
  }
}