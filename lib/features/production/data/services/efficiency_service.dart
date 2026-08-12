// lib/features/production/data/services/efficiency_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise OEE (Overall Equipment Effectiveness) and Production Efficiency calculation service.
class EfficiencyService {
  final FirebaseFirestore _firestore;

  EfficiencyService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Computes production line efficiency based on planned vs actual outputs.
  Future<double> calculateLineEfficiency({
    required String productionOrderId,
    required double plannedOutput,
    required double actualOutput,
  }) async {
    if (plannedOutput <= 0) return 0.0;

    final efficiency = (actualOutput / plannedOutput) * 100.0;

    try {
      await _firestore.collection('line_efficiencies').doc(productionOrderId).set({
        'productionOrderId': productionOrderId,
        'plannedOutput': plannedOutput,
        'actualOutput': actualOutput,
        'efficiencyPercentage': efficiency,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to record efficiency: ${e.message}');
    }

    return efficiency;
  }
}