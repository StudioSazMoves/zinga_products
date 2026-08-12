// lib/features/production/domain/models/lot_tracking_model.dart

import 'package:equatable/equatable.dart';

/// Tracks lot details for incoming raw materials or component sub-lots.
class LotTrackingModel extends Equatable {
  final String lotId;
  final String lotNumber;
  final String materialId;
  final String materialName;
  final double initialQuantity;
  final double remainingQuantity;
  final String unit;
  final DateTime receivedDate;
  final DateTime expiryDate;
  final String supplierId;
  final String supplierName;

  const LotTrackingModel({
    required this.lotId,
    required this.lotNumber,
    required this.materialId,
    required this.materialName,
    required this.initialQuantity,
    required this.remainingQuantity,
    this.unit = 'kg',
    required this.receivedDate,
    required this.expiryDate,
    required this.supplierId,
    required this.supplierName,
  });

  bool get isExpired => DateTime.now().isAfter(expiryDate);

  LotTrackingModel copyWith({
    String? lotId,
    String? lotNumber,
    String? materialId,
    String? materialName,
    double? initialQuantity,
    double? remainingQuantity,
    String? unit,
    DateTime? receivedDate,
    DateTime? expiryDate,
    String? supplierId,
    String? supplierName,
  }) {
    return LotTrackingModel(
      lotId: lotId ?? this.lotId,
      lotNumber: lotNumber ?? this.lotNumber,
      materialId: materialId ?? this.materialId,
      materialName: materialName ?? this.materialName,
      initialQuantity: initialQuantity ?? this.initialQuantity,
      remainingQuantity: remainingQuantity ?? this.remainingQuantity,
      unit: unit ?? this.unit,
      receivedDate: receivedDate ?? this.receivedDate,
      expiryDate: expiryDate ?? this.expiryDate,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'lotId': lotId,
      'lotNumber': lotNumber,
      'materialId': materialId,
      'materialName': materialName,
      'initialQuantity': initialQuantity,
      'remainingQuantity': remainingQuantity,
      'unit': unit,
      'receivedDate': receivedDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'supplierId': supplierId,
      'supplierName': supplierName,
    };
  }

  factory LotTrackingModel.fromJson(Map<String, dynamic> json) {
    return LotTrackingModel(
      lotId: json['lotId'] as String? ?? '',
      lotNumber: json['lotNumber'] as String? ?? '',
      materialId: json['materialId'] as String? ?? '',
      materialName: json['materialName'] as String? ?? '',
      initialQuantity: (json['initialQuantity'] as num?)?.toDouble() ?? 0.0,
      remainingQuantity: (json['remainingQuantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'kg',
      receivedDate: json['receivedDate'] != null ? DateTime.parse(json['receivedDate'] as String) : DateTime.now(),
      expiryDate: json['expiryDate'] != null ? DateTime.parse(json['expiryDate'] as String) : DateTime.now().add(const Duration(days: 365)),
      supplierId: json['supplierId'] as String? ?? '',
      supplierName: json['supplierName'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    lotId,
    lotNumber,
    materialId,
    materialName,
    initialQuantity,
    remainingQuantity,
    unit,
    receivedDate,
    expiryDate,
    supplierId,
    supplierName,
  ];
}