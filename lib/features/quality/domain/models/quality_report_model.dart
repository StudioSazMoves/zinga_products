// lib/features/quality/domain/models/quality_report_model.dart

import 'package:equatable/equatable.dart';
import 'quality_check_model.dart';

/// Represents an aggregated enterprise quality assurance report.
class QualityReportModel extends Equatable {
  final String reportId;
  final String title;
  final List<QualityCheckModel> inspections;
  final double averageQualityScore;
  final int totalInspected;
  final int totalPassed;
  final int totalFailed;
  final String generatedBy;
  final DateTime generatedDate;

  const QualityReportModel({
    required this.reportId,
    required this.title,
    required this.inspections,
    required this.averageQualityScore,
    required this.totalInspected,
    required this.totalPassed,
    required this.totalFailed,
    required this.generatedBy,
    required this.generatedDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'reportId': reportId,
      'title': title,
      'inspections': inspections.map((i) => i.toJson()).toList(),
      'averageQualityScore': averageQualityScore,
      'totalInspected': totalInspected,
      'totalPassed': totalPassed,
      'totalFailed': totalFailed,
      'generatedBy': generatedBy,
      'generatedDate': generatedDate.toIso8601String(),
    };
  }

  factory QualityReportModel.fromJson(Map<String, dynamic> json) {
    return QualityReportModel(
      reportId: json['reportId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      inspections: (json['inspections'] as List<dynamic>?)
          ?.map((i) => QualityCheckModel.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
      averageQualityScore: (json['averageQualityScore'] as num?)?.toDouble() ?? 0.0,
      totalInspected: json['totalInspected'] as int? ?? 0,
      totalPassed: json['totalPassed'] as int? ?? 0,
      totalFailed: json['totalFailed'] as int? ?? 0,
      generatedBy: json['generatedBy'] as String? ?? '',
      generatedDate: json['generatedDate'] != null
          ? DateTime.parse(json['generatedDate'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    reportId,
    title,
    inspections,
    averageQualityScore,
    totalInspected,
    totalPassed,
    totalFailed,
    generatedBy,
    generatedDate,
  ];
}