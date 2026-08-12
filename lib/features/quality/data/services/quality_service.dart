// lib/features/quality/data/services/quality_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/quality_check_model.dart';

/// Enterprise Quality Control Service for managing inspections, approvals, and quality records.
class QualityService {
  final FirebaseFirestore _firestore;

  QualityService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Saves an enterprise quality inspection record.
  Future<void> submitInspection(QualityCheckModel inspection) async {
    try {
      await _firestore
          .collection('quality_inspections')
          .doc(inspection.inspectionId)
          .set(inspection.toJson());
    } on FirebaseException catch (e) {
      throw Exception('Failed to submit quality inspection: ${e.message}');
    }
  }

  /// Retrieves quality inspections by stage (Incoming, In-Process, Finished Goods).
  Future<List<QualityCheckModel>> getInspectionsByStage(InspectionStage stage) async {
    try {
      final snapshot = await _firestore
          .collection('quality_inspections')
          .where('stage', isEqualTo: stage.name)
          .get();

      return snapshot.docs
          .map((doc) => QualityCheckModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch inspections by stage: $e');
    }
  }

  /// Updates quality decision status (Pass, Fail, Rework, Approved).
  Future<void> updateDecision({
    required String inspectionId,
    required QualityDecision newDecision,
    required String updatedBy,
  }) async {
    try {
      await _firestore.collection('quality_inspections').doc(inspectionId).update({
        'decision': newDecision.name,
        'remarks': 'Decision updated to ${newDecision.name} by $updatedBy',
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to update quality decision: ${e.message}');
    }
  }
}