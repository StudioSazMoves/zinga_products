// lib/features/production/data/services/production_analytics_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Analytics Service aggregating comprehensive manufacturing metrics and operational insights.
class ProductionAnalyticsService {
  final FirebaseFirestore _firestore;

  ProductionAnalyticsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Retrieves aggregate overall production efficiency metrics for a given plant or period.
  Future<Map<String, dynamic>> getOverallEfficiencyMetrics() async {
    try {
      final snapshot = await _firestore.collection('production_yields').get();

      if (snapshot.docs.isEmpty) {
        return {
          'averageYield': 0.0,
          'totalBatchesAnalyzed': 0,
        };
      }

      double totalYield = 0.0;
      for (final doc in snapshot.docs) {
        final data = doc.data();
        totalYield += (data['yieldPercentage'] as num?)?.toDouble() ?? 0.0;
      }

      final count = snapshot.docs.length;
      return {
        'averageYield': totalYield / count,
        'totalBatchesAnalyzed': count,
      };
    } catch (e) {
      throw Exception('Failed to calculate overall efficiency metrics: $e');
    }
  }
}