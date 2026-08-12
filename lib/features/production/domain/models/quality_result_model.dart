// lib/features/production/domain/models/quality_result_model.dart

import 'package:equatable/equatable.dart';

/// Represents quality inspection results for production output.
class QualityResultModel extends Equatable {
  final String inspectionId;
  final String batchNumber;
  final double acceptedQuantity;
  final double rejectedQuantity;
  final String inspectionStatus; // e.g., Passed, Failed, Conditional
  final String inspectorName;
  final String remarks;
  final DateTime inspectionDate;

  const QualityResultModel({
    required this.inspectionId,
    required this.batchNumber,
    required this.acceptedQuantity,
    required this.rejectedQuantity,
    required this.inspectionStatus,
    required this.inspectorName,
    this.remarks = '',
    required this.inspectionDate,
  });

  QualityResultModel copyWith({
    String? inspectionId,
    String? batchNumber,
    double? acceptedQuantity,
    double? rejectedQuantity,
    String? inspectionStatus,
    String? inspectorName,
    String? remarks,
    DateTime? inspectionDate,
  }) {
    return QualityResultModel(
      inspectionId: inspectionId ?? this.inspectionId,
      batchNumber: batchNumber ?? this.batchNumber,
      acceptedQuantity: acceptedQuantity ?? this.acceptedQuantity,
      rejectedQuantity: rejectedQuantity ?? this.rejectedQuantity,
      inspectionStatus: inspectionStatus ?? this.inspectionStatus,
      inspectorName: inspectorName ?? this.inspectorName,
      remarks: remarks ?? this.remarks,
      inspectionDate: inspectionDate ?? this.inspectionDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'inspectionId': inspectionId,
      'batchNumber': batchNumber,
      'acceptedQuantity': acceptedQuantity,
      'rejectedQuantity': rejectedQuantity,
      'inspectionStatus': inspectionStatus,
      'inspectorName': inspectorName,
      'remarks': remarks,
      'inspectionDate': inspectionDate.toIso8601String(),
    };
  }

  factory QualityResultModel.fromJson(Map<String, dynamic> json) {
    return QualityResultModel(
      inspectionId: json['inspectionId'] as String? ?? '',
      batchNumber: json['batchNumber'] as String? ?? '',
      acceptedQuantity: (json['acceptedQuantity'] as num?)?.toDouble() ?? 0.0,
      rejectedQuantity: (json['rejectedQuantity'] as num?)?.toDouble() ?? 0.0,
      inspectionStatus: json['inspectionStatus'] as String? ?? 'Pending',
      inspectorName: json['inspectorName'] as String? ?? '',
      remarks: json['remarks'] as String? ?? '',
      inspectionDate: json['inspectionDate'] != null ? DateTime.parse(json['inspectionDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    inspectionId,
    batchNumber,
    acceptedQuantity,
    rejectedQuantity,
    inspectionStatus,
    inspectorName,
    remarks,
    inspectionDate,
  ];
}