// lib/features/reports/domain/models/report_filter_model.dart

import 'package:equatable/equatable.dart';

/// Encapsulates filtering parameters for report generation.
class ReportFilterModel extends Equatable {
  final String reportType;
  final DateTime startDate;
  final DateTime endDate;
  final String? branchId;
  final String? warehouseId;
  final String? categoryId;

  const ReportFilterModel({
    required this.reportType,
    required this.startDate,
    required this.endDate,
    this.branchId,
    this.warehouseId,
    this.categoryId,
  });

  ReportFilterModel copyWith({
    String? reportType,
    DateTime? startDate,
    DateTime? endDate,
    String? branchId,
    String? warehouseId,
    String? categoryId,
  }) {
    return ReportFilterModel(
      reportType: reportType ?? this.reportType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      branchId: branchId ?? this.branchId,
      warehouseId: warehouseId ?? this.warehouseId,
      categoryId: categoryId ?? this.categoryId,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'reportType': reportType,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'branchId': branchId,
      'warehouseId': warehouseId,
      'categoryId': categoryId,
    };
  }

  factory ReportFilterModel.fromJson(Map<String, dynamic> json) {
    return ReportFilterModel(
      reportType: json['reportType'] as String? ?? '',
      startDate: json['startDate'] != null ? DateTime.parse(json['startDate'] as String) : DateTime.now().subtract(const Duration(days: 30)),
      endDate: json['endDate'] != null ? DateTime.parse(json['endDate'] as String) : DateTime.now(),
      branchId: json['branchId'] as String?,
      warehouseId: json['warehouseId'] as String?,
      categoryId: json['categoryId'] as String?,
    );
  }

  @override
  List<Object?> get props => [reportType, startDate, endDate, branchId, warehouseId, categoryId];
}