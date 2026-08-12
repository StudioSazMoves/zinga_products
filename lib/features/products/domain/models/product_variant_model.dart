// lib/features/products/domain/models/product_variant_model.dart

import 'package:equatable/equatable.dart';
import 'product_price_model.dart';
import 'product_barcode_model.dart';
import 'product_status.dart';

/// Represents a specific variation of a product (e.g., 100g packet vs 500g packet).
class ProductVariantModel extends Equatable {
  final String variantId;
  final String sku;
  final String variantName; // e.g., "100g Pack"
  final String unit; // e.g., "g", "ml"
  final double unitValue; // e.g., 100
  final ProductPriceModel pricing;
  final ProductBarcodeModel? barcode;
  final ProductStatus status;
  final int stockQuantity;

  const ProductVariantModel({
    required this.variantId,
    required this.sku,
    required this.variantName,
    required this.unit,
    required this.unitValue,
    required this.pricing,
    this.barcode,
    this.status = ProductStatus.active,
    this.stockQuantity = 0,
  });

  ProductVariantModel copyWith({
    String? variantId,
    String? sku,
    String? variantName,
    String? unit,
    double? unitValue,
    ProductPriceModel? pricing,
    ProductBarcodeModel? barcode,
    ProductStatus? status,
    int? stockQuantity,
  }) {
    return ProductVariantModel(
      variantId: variantId ?? this.variantId,
      sku: sku ?? this.sku,
      variantName: variantName ?? this.variantName,
      unit: unit ?? this.unit,
      unitValue: unitValue ?? this.unitValue,
      pricing: pricing ?? this.pricing,
      barcode: barcode ?? this.barcode,
      status: status ?? this.status,
      stockQuantity: stockQuantity ?? this.stockQuantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'variantId': variantId,
      'sku': sku,
      'variantName': variantName,
      'unit': unit,
      'unitValue': unitValue,
      'pricing': pricing.toJson(),
      'barcode': barcode?.toJson(),
      'status': status.toJson(),
      'stockQuantity': stockQuantity,
    };
  }

  factory ProductVariantModel.fromJson(Map<String, dynamic> json) {
    return ProductVariantModel(
      variantId: json['variantId'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      variantName: json['variantName'] as String? ?? '',
      unit: json['unit'] as String? ?? '',
      unitValue: (json['unitValue'] as num?)?.toDouble() ?? 0.0,
      pricing: json['pricing'] != null
          ? ProductPriceModel.fromJson(json['pricing'] as Map<String, dynamic>)
          : const ProductPriceModel(costPrice: 0, wholesalePrice: 0, retailPrice: 0),
      barcode: json['barcode'] != null
          ? ProductBarcodeModel.fromJson(json['barcode'] as Map<String, dynamic>)
          : null,
      status: json['status'] != null
          ? ProductStatus.fromJson(json['status'] as String)
          : ProductStatus.draft,
      stockQuantity: json['stockQuantity'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    variantId,
    sku,
    variantName,
    unit,
    unitValue,
    pricing,
    barcode,
    status,
    stockQuantity,
  ];
}