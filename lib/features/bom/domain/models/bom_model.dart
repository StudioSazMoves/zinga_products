// lib/features/bom/domain/models/bom_model.dart

import 'package:equatable/equatable.dart';
import 'bom_status.dart';
import 'bom_constants.dart';
import 'bom_item_model.dart';

/// Master Enterprise Bill of Materials (BOM) Model for ZINGA PRODUCTS Herbal Manufacturing.
class BomModel extends Equatable {
  final String bomId;
  final String bomCode;
  final String productId;
  final String productName;
  final String version;
  final String description;
  final int revisionNumber;
  final DateTime effectiveDate;
  final DateTime? expiryDate;
  final double estimatedCost;
  final double estimatedProductionTime; // In hours
  final BomStatus status;
  final List<BomItemModel> items;
  final String createdBy;
  final String? updatedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const BomModel({
    required this.bomId,
    required this.bomCode,
    required this.productId,
    required this.productName,
    this.version = BomConstants.defaultVersion,
    this.description = '',
    this.revisionNumber = BomConstants.initialRevisionNumber,
    required this.effectiveDate,
    this.expiryDate,
    this.estimatedCost = 0.0,
    this.estimatedProductionTime = 0.0,
    this.status = BomStatus.draft,
    required this.items,
    required this.createdBy,
    this.updatedBy,
    required this.createdDate,
    this.updatedDate,
  });

  BomModel copyWith({
    String? bomId,
    String? bomCode,
    String? productId,
    String? productName,
    String? version,
    String? description,
    int? revisionNumber,
    DateTime? effectiveDate,
    DateTime? expiryDate,
    double? estimatedCost,
    double? estimatedProductionTime,
    BomStatus? status,
    List<BomItemModel>? items,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return BomModel(
      bomId: bomId ?? this.bomId,
      bomCode: bomCode ?? this.bomCode,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      version: version ?? this.version,
      description: description ?? this.description,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      effectiveDate: effectiveDate ?? this.effectiveDate,
      expiryDate: expiryDate ?? this.expiryDate,
      estimatedCost: estimatedCost ?? this.estimatedCost,
      estimatedProductionTime: estimatedProductionTime ?? this.estimatedProductionTime,
      status: status ?? this.status,
      items: items ?? this.items,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bomId': bomId,
      'bomCode': bomCode,
      'productId': productId,
      'productName': productName,
      'version': version,
      'description': description,
      'revisionNumber': revisionNumber,
      'effectiveDate': effectiveDate.toIso8601String(),
      'expiryDate': expiryDate?.toIso8601String(),
      'estimatedCost': estimatedCost,
      'estimatedProductionTime': estimatedProductionTime,
      'status': status.toJson(),
      'items': items.map((i) => i.toJson()).toList(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory BomModel.fromJson(Map<String, dynamic> json) {
    return BomModel(
      bomId: json['bomId'] as String? ?? '',
      bomCode: json['bomCode'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      version: json['version'] as String? ?? BomConstants.defaultVersion,
      description: json['description'] as String? ?? '',
      revisionNumber: json['revisionNumber'] as int? ?? BomConstants.initialRevisionNumber,
      effectiveDate: json['effectiveDate'] != null ? DateTime.parse(json['effectiveDate'] as String) : DateTime.now(),
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate'] as String) : null,
      estimatedCost: (json['estimatedCost'] as num?)?.toDouble() ?? 0.0,
      estimatedProductionTime: (json['estimatedProductionTime'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] != null ? BomStatus.fromJson(json['status'] as String) : BomStatus.draft,
      items: (json['items'] as List<dynamic>?)
          ?.map((i) => BomItemModel.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String?,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
    bomId,
    bomCode,
    productId,
    productName,
    version,
    description,
    revisionNumber,
    effectiveDate,
    expiryDate,
    estimatedCost,
    estimatedProductionTime,
    status,
    items,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}