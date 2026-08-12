// lib/features/production/data/services/manufacturing_report_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Service for compiling and archiving Monthly and Yearly Manufacturing Reports.
class ManufacturingReportService {
  final FirebaseFirestore _firestore;

  ManufacturingReportService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Generates and stores a comprehensive monthly or yearly manufacturing performance report.
  Future<void> generatePeriodReport({
    required String reportId,
    required String periodType, // 'MONTHLY' or 'YEARLY'
    required String periodKey, // e.g., '2026-08' or '2026'
    required String generatedBy,
    required Map<String, dynamic> aggregateMetrics,
  }) async {
    try {
      await _firestore.collection('manufacturing_reports').doc(reportId).set({
        'reportId': reportId,
        'periodType': periodType,
        'periodKey': periodKey,
        'metrics': aggregateMetrics,
        'generatedBy': generatedBy,
        'generatedDate': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to generate period manufacturing report: ${e.message}');
    }
  }

  /// Retrieves an archived manufacturing report by ID.
  Future<Map<String, dynamic>> getReportById(String reportId) async {
    try {
      final doc = await _firestore.collection('manufacturing_reports').doc(reportId).get();
      if (!doc.exists || doc.data() == null) {
        throw Exception('Manufacturing report not found: $reportId');
      }
      return doc.data()!;
    } catch (e) {
      throw Exception('Failed to fetch manufacturing report: $e');
    }
  }
}