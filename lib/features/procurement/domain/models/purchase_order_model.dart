// lib/features/procurement/domain/models/purchase_order_model.dart

import 'package:equatable/equatable.dart';

/// Represents individual line items within an enterprise Purchase Order (PO).
class PurchaseOrderLineModel extends Equatable {
  final String itemId;
  final String itemName;
  final double orderedQuantity;
  final double receivedQuantity;
  final double unitCost;
  final double taxRate;

  const PurchaseOrderLineModel({
    required this.itemId,
    required this.itemName,
    required this.orderedQuantity,
    required this.receivedQuantity,
    required this.unitCost,
    this.taxRate = 0.0,
  });

  double get lineTotal => orderedQuantity * unitCost * (1 + taxRate / 100);

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemName': itemName,
      'orderedQuantity': orderedQuantity,
      'receivedQuantity': receivedQuantity,
      'unitCost': unitCost,
      'taxRate': taxRate,
    };
  }

  factory PurchaseOrderLineModel.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderLineModel(
      itemId: json['itemId'] as String? ?? '',
      itemName: json['itemName'] as String? ?? '',
      orderedQuantity: (json['orderedQuantity'] as num?)?.toDouble() ?? 0.0,
      receivedQuantity: (json['receivedQuantity'] as num?)?.toDouble() ?? 0.0,
      unitCost: (json['unitCost'] as num?)?.toDouble() ?? 0.0,
      taxRate: (json['taxRate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [itemId, itemName, orderedQuantity, receivedQuantity, unitCost, taxRate];
}

/// Master Purchase Order model supporting full procurement lifecycle (Draft, Approved, Ordered, Received, Closed).
class PurchaseOrderModel extends Equatable {
  final String poId;
  final String poNumber;
  final String supplierId;
  final String supplierName;
  final DateTime orderDate;
  final DateTime expectedDeliveryDate;
  final List<PurchaseOrderLineModel> lines;
  final String status; // Draft, Pending Approval, Ordered, Partially Received, Received, Closed
  final String warehouseId;
  final String createdBy;
  final String notes;

  const PurchaseOrderModel({
    required this.poId,
    required this.poNumber,
    required this.supplierId,
    required this.supplierName,
    required this.orderDate,
    required this.expectedDeliveryDate,
    required this.lines,
    required this.status,
    required this.warehouseId,
    required this.createdBy,
    this.notes = '',
  });

  double get totalAmount => lines.fold(0.0, (sum, line) => sum + line.lineTotal);

  Map<String, dynamic> toJson() {
    return {
      'poId': poId,
      'poNumber': poNumber,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'orderDate': orderDate.toIso8601String(),
      'expectedDeliveryDate': expectedDeliveryDate.toIso8601String(),
      'lines': lines.map((l) => l.toJson()).toList(),
      'status': status,
      'warehouseId': warehouseId,
      'createdBy': createdBy,
      'notes': notes,
    };
  }

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderModel(
      poId: json['poId'] as String? ?? '',
      poNumber: json['poNumber'] as String? ?? '',
      supplierId: json['supplierId'] as String? ?? '',
      supplierName: json['supplierName'] as String? ?? '',
      orderDate: json['orderDate'] != null ? DateTime.parse(json['orderDate'] as String) : DateTime.now(),
      expectedDeliveryDate: json['expectedDeliveryDate'] != null
          ? DateTime.parse(json['expectedDeliveryDate'] as String)
          : DateTime.now().add(const Duration(days: 7)),
      lines: (json['lines'] as List<dynamic>?)
          ?.map((l) => PurchaseOrderLineModel.fromJson(l as Map<String, dynamic>))
          .toList() ??
          [],
      status: json['status'] as String? ?? 'Draft',
      warehouseId: json['warehouseId'] as String? ?? 'WH_MAIN',
      createdBy: json['createdBy'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    poId,
    poNumber,
    supplierId,
    supplierName,
    orderDate,
    expectedDeliveryDate,
    lines,
    status,
    warehouseId,
    createdBy,
    notes,
  ];
}