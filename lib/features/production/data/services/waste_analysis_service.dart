// lib/features/production/data/services/waste_analysis_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Waste Analysis Service for tracking process waste, spillage, and rejection metrics.
class WasteAnalysisService {
  final FirebaseFirestore _firestore;

  WasteAnalysisService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Aggregates total material waste and scrap volumes across manufacturing lines.
  Future<Map<String, dynamic>> getWasteSummaryReport() async {
    try {
      final snapshot = await _firestore.collection('damaged_inventory').get();

      double totalDamagedQuantity = 0.0;
      final Map<String, double> wasteByMaterial = {};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final materialName = data['materialName'] as String? ?? 'Unknown';
        final qty = (data['quantity'] as num?)?.toDouble() ?? 0.0;

        totalDamagedQuantity += qty;
        wasteByMaterial[materialName] = (wasteByMaterial[materialName] ?? 0.0) + qty;
      }

      return {
        'totalDamagedQuantity': totalDamagedQuantity,
        'wasteByMaterial': wasteByMaterial,
        'recordedIncidents': snapshot.docs.length,
      };
    } catch (e) {
      throw Exception('Failed to generate waste summary report: $e');
    }
  }
}