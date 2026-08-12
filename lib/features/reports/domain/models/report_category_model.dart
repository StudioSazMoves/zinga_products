// lib/features/reports/domain/models/report_category_model.dart

import 'package:equatable/equatable.dart';

/// Represents a distinct category of enterprise reports.
class ReportCategoryModel extends Equatable {
  final String categoryId;
  final String categoryName;
  final String description;
  final String iconName;

  const ReportCategoryModel({
    required this.categoryId,
    required this.categoryName,
    required this.description,
    this.iconName = 'assessment',
  });

  Map<String, dynamic> toJson() {
    return {
      'categoryId': categoryId,
      'categoryName': categoryName,
      'description': description,
      'iconName': iconName,
    };
  }

  factory ReportCategoryModel.fromJson(Map<String, dynamic> json) {
    return ReportCategoryModel(
      categoryId: json['categoryId'] as String? ?? '',
      categoryName: json['categoryName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      iconName: json['iconName'] as String? ?? 'assessment',
    );
  }

  @override
  List<Object?> get props => [categoryId, categoryName, description, iconName];
}