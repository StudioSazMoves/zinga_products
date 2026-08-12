// lib/features/quality/domain/models/quality_check_model.dart

import 'package:equatable/equatable.dart';
import 'quality_parameter_model.dart';

/// Inspection category classifications.
enum InspectionStage { incoming, inProcess, finishedGoods }

/// Overall quality decision results.
enum QualityDecision { pass, fail, rework, approved }

/// Encapsulates a complete quality inspection event across manufacturing stages.
class QualityCheckModel extends Equatable {
  final String inspectionId;
  final String referenceId; // e.g., Purchase Order ID, Production Order ID, or Batch Number
  final InspectionStage stage;
  final List<QualityParameterModel> parameters;
  final double qualityScore; // Percentage score (0 - 100)
  final QualityDecision decision;
  final String inspectorName;
  final String remarks;
  final DateTime inspectionDate;

  const QualityCheckModel({
    required this.inspectionId,
    required this.referenceId,
    required this.stage,
    required this.parameters,
    required this.qualityScore,
    required this.decision,
    required this.inspectorName,
    this.remarks = '',
    required this.inspectionDate,
  });

  QualityCheckModel copyWith({
    String? inspectionId,
    String? referenceId,
    InspectionStage? stage,
    List<QualityParameterModel>? parameters,
    double? qualityScore,
    QualityDecision? decision,
    String? inspectorName,
    String? remarks,
    DateTime? inspectionDate,
  }) {
    return QualityCheckModel(
      inspectionId: inspectionId ?? this.inspectionId,
      referenceId: referenceId ?? this.referenceId,
      stage: stage ?? this.stage,
      parameters: parameters ?? this.parameters,
      qualityScore: qualityScore ?? this.qualityScore,
      decision: decision ?? this.decision,
      inspectorName: inspectorName ?? this.inspectorName,
      remarks: remarks ?? this.remarks,
      inspectionDate: inspectionDate ?? this.inspectionDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inspectionId': inspectionId,
      'referenceId': referenceId,
      'stage': stage.name,
      'parameters': parameters.map((p) => p.toJson()).toList(),
      'qualityScore': qualityScore,
      'decision': decision.name,
      'inspectorName': inspectorName,
      'remarks': remarks,
      'inspectionDate': inspectionDate.toIso8601String(),
    };
  }

  factory QualityCheckModel.fromJson(Map<String, dynamic> json) {
    return QualityCheckModel(
      inspectionId: json['inspectionId'] as String? ?? '',
      referenceId: json['referenceId'] as String? ?? '',
      stage: InspectionStage.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['stage'] as String?)?.toLowerCase(),
        orElse: () => InspectionStage.incoming,
      ),
      parameters: (json['parameters'] as List<dynamic>?)
          ?.map((p) => QualityParameterModel.fromJson(p as Map<String, dynamic>))
          .toList() ??
          [],
      qualityScore: (json['qualityScore'] as num?)?.toDouble() ?? 0.0,
      decision: QualityDecision.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['decision'] as String?)?.toLowerCase(),
        orElse: () => QualityDecision.fail,
      ),
      inspectorName: json['inspectorName'] as String? ?? '',
      remarks: json['remarks'] as String? ?? '',
      inspectionDate: json['inspectionDate'] != null
          ? DateTime.parse(json['inspectionDate'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    inspectionId,
    referenceId,
    stage,
    parameters,
    qualityScore,
    decision,
    inspectorName,
    remarks,
    inspectionDate,
  ];
}