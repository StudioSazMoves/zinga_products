// lib/features/suppliers/domain/models/supplier_performance_model.dart

import 'package:equatable/equatable.dart';

/// Enterprise model summarizing a supplier's delivery and financial performance.
class SupplierPerformanceModel extends Equatable {
  final String supplierId;
  final int totalOrdersFulfilled;
  final int onTimeDeliveries;
  final int delayedDeliveries;
  final double totalPurchaseValue;
  final double averageFulfillmentDays;

  const SupplierPerformanceModel({
    required this.supplierId,
    this.totalOrdersFulfilled = 0,
    this.onTimeDeliveries = 0,
    this.delayedDeliveries = 0,
    this.totalPurchaseValue = 0.0,
    this.averageFulfillmentDays = 0.0,
  });

  /// Computes the On-Time Delivery (OTD) percentage.
  double get onTimeDeliveryPercentage {
    if (totalOrdersFulfilled == 0) return 0.0;
    return (onTimeDeliveries / totalOrdersFulfilled) * 100;
  }

  SupplierPerformanceModel copyWith({
    String? supplierId,
    int? totalOrdersFulfilled,
    int? onTimeDeliveries,
    int? delayedDeliveries,
    double? totalPurchaseValue,
    double? averageFulfillmentDays,
  }) {
    return SupplierPerformanceModel(
      supplierId: supplierId ?? this.supplierId,
      totalOrdersFulfilled: totalOrdersFulfilled ?? this.totalOrdersFulfilled,
      onTimeDeliveries: onTimeDeliveries ?? this.onTimeDeliveries,
      delayedDeliveries: delayedDeliveries ?? this.delayedDeliveries,
      totalPurchaseValue: totalPurchaseValue ?? this.totalPurchaseValue,
      averageFulfillmentDays: averageFulfillmentDays ?? this.averageFulfillmentDays,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'supplierId': supplierId,
      'totalOrdersFulfilled': totalOrdersFulfilled,
      'onTimeDeliveries': onTimeDeliveries,
      'delayedDeliveries': delayedDeliveries,
      'totalPurchaseValue': totalPurchaseValue,
      'averageFulfillmentDays': averageFulfillmentDays,
    };
  }

  factory SupplierPerformanceModel.fromJson(Map<String, dynamic> json) {
    return SupplierPerformanceModel(
      supplierId: json['supplierId'] as String? ?? '',
      totalOrdersFulfilled: json['totalOrdersFulfilled'] as int? ?? 0,
      onTimeDeliveries: json['onTimeDeliveries'] as int? ?? 0,
      delayedDeliveries: json['delayedDeliveries'] as int? ?? 0,
      totalPurchaseValue: (json['totalPurchaseValue'] as num?)?.toDouble() ?? 0.0,
      averageFulfillmentDays: (json['averageFulfillmentDays'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [
    supplierId,
    totalOrdersFulfilled,
    onTimeDeliveries,
    delayedDeliveries,
    totalPurchaseValue,
    averageFulfillmentDays,
  ];
}