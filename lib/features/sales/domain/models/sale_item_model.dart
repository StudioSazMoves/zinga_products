// lib/features/sales/domain/models/sale_item_model.dart

import 'package:equatable/equatable.dart';

/// Represents an individual line item in a sales invoice.
class SaleItemModel extends Equatable {
  final String itemId;
  final String productId;
  final String productName;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double discount;
  final double tax;
  final double totalPrice;

  const SaleItemModel({
    required this.itemId,
    required this.productId,
    required this.productName,
    required this.quantity,
    this.unit = 'units',
    required this.unitPrice,
    this.discount = 0.0,
    this.tax = 0.0,
    required this.totalPrice,
  });

  SaleItemModel copyWith({
    String? itemId,
    String? productId,
    String? productName,
    double? quantity,
    String? unit,
    double? unitPrice,
    double? discount,
    double? tax,
    double? totalPrice,
  }) {
    return SaleItemModel(
      itemId: itemId ?? this.itemId,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemId': itemId,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
      'discount': discount,
      'tax': tax,
      'totalPrice': totalPrice,
    };
  }

  factory SaleItemModel.fromJson(Map<String, dynamic> json) {
    return SaleItemModel(
      itemId: json['itemId'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'units',
      unitPrice: (json['unitPrice'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? 0.0,
      tax: (json['tax'] as num?)?.toDouble() ?? 0.0,
      totalPrice: (json['totalPrice'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [
    itemId,
    productId,
    productName,
    quantity,
    unit,
    unitPrice,
    discount,
    tax,
    totalPrice,
  ];
}