// lib/features/production/domain/models/material_issue_model.dart

import 'package:equatable/equatable.dart';
import 'material_consumption_model.dart';

/// Represents materials issued from the warehouse for a specific production order.
class MaterialIssueModel extends Equatable {
  final String issueId;
  final String productionOrderId;
  final String warehouseId;
  final List<MaterialConsumptionModel> items;
  final String issuedBy;
  final String receivedBy;
  final DateTime issueDate;
  final String notes;

  const MaterialIssueModel({
    required this.issueId,
    required this.productionOrderId,
    required this.warehouseId,
    required this.items,
    required this.issuedBy,
    required this.receivedBy,
    required this.issueDate,
    this.notes = '',
  });

  MaterialIssueModel copyWith({
    String? issueId,
    String? productionOrderId,
    String? warehouseId,
    List<MaterialConsumptionModel>? items,
    String? issuedBy,
    String? receivedBy,
    DateTime? issueDate,
    String? notes,
  }) {
    return MaterialIssueModel(
      issueId: issueId ?? this.issueId,
      productionOrderId: productionOrderId ?? this.productionOrderId,
      warehouseId: warehouseId ?? this.warehouseId,
      items: items ?? this.items,
      issuedBy: issuedBy ?? this.issuedBy,
      receivedBy: receivedBy ?? this.receivedBy,
      issueDate: issueDate ?? this.issueDate,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'issueId': issueId,
      'productionOrderId': productionOrderId,
      'warehouseId': warehouseId,
      'items': items.map((i) => i.toJson()).toList(),
      'issuedBy': issuedBy,
      'receivedBy': receivedBy,
      'issueDate': issueDate.toIso8601String(),
      'notes': notes,
    };
  }

  factory MaterialIssueModel.fromJson(Map<String, dynamic> json) {
    return MaterialIssueModel(
      issueId: json['issueId'] as String? ?? '',
      productionOrderId: json['productionOrderId'] as String? ?? '',
      warehouseId: json['warehouseId'] as String? ?? '',
      items: (json['items'] as List<dynamic>?)
          ?.map((i) => MaterialConsumptionModel.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
      issuedBy: json['issuedBy'] as String? ?? '',
      receivedBy: json['receivedBy'] as String? ?? '',
      issueDate: json['issueDate'] != null ? DateTime.parse(json['issueDate'] as String) : DateTime.now(),
      notes: json['notes'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    issueId,
    productionOrderId,
    warehouseId,
    items,
    issuedBy,
    receivedBy,
    issueDate,
    notes,
  ];
}