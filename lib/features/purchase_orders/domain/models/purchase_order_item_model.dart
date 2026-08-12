// lib/features/purchase_orders/domain/models/purchase_order_item_model.dart

import 'package:equatable/equatable.dart';

/// Encapsulates individual line items within a Purchase Order.
class PurchaseOrderItemModel extends Equatable {
  final String itemId;
  final String itemCode;
  final String itemName;
  final double quantityOrdered;
  final double quantityReceived;
  final double unitPrice;
  final double taxRate; // Percentage e.g., 15.0 for 15% VAT

  const PurchaseOrderItemModel({
    required this.itemId,
    required this.itemCode,
    required this.itemName,
    required this.quantityOrdered,
    this.quantityReceived = 0.0,
    required this.unitPrice,
    this.taxRate = 0.0,
  });

  /// Computes total price for this line item including tax.
  double get totalPrice {
    final subtotal = quantityOrdered * unitPrice;
    final tax = subtotal * (taxRate / 100);
    return subtotal + tax;
  }

  PurchaseOrderItemModel copyWith({
    String? itemId,
    String? itemCode,
    String? itemName,
    double? quantityOrdered,
    double? quantityReceived,
    double? unitPrice,
    double? taxRate,
  }) {
    return PurchaseOrderItemModel(
      itemId: itemId ?? this.itemId,
      itemCode: itemCode ?? this.itemCode,
      itemName: itemName ?? this.itemName,
      quantityOrdered: quantityOrdered ?? this.quantityOrdered,
      quantityReceived: quantityReceived ?? this.quantityReceived,
      unitPrice: unitPrice ?? this.unitPrice,
      taxRate: taxRate ?? this.taxRate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'itemCode': itemCode,
      'itemName': itemName,
      'quantityOrdered': quantityOrdered,
      'quantityReceived': quantityReceived,
      'unitPrice': unitPrice,
      'taxRate': taxRate,
    };
  }

  factory PurchaseOrderItemModel.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderItemModel(
      itemId: json['itemId'] as String? ?? '',
      itemCode: json['itemCode'] as String? ?? '',
      itemName: json['itemName'] as String? ?? '',
      quantityOrdered: (json['quantityOrdered'] as num?)?.toDouble() ?? 0.0,
      quantityReceived: (json['quantityReceived'] as num?)?.toDouble() ?? 0.0,
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      taxRate: (json['taxRate'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [
    itemId,
    itemCode,
    itemName,
    quantityOrdered,
    quantityReceived,
    unitPrice,
    taxRate,
  ];
}