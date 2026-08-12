// lib/features/products/domain/models/product_price_model.dart

import 'package:equatable/equatable.dart';

/// Represents complex pricing structures for an enterprise product.
class ProductPriceModel extends Equatable {
  final double costPrice;
  final double wholesalePrice;
  final double retailPrice;
  final double? distributorPrice;
  final double? exportPrice; // Essential for Export operations
  final String currency;
  final double taxPercentage;

  const ProductPriceModel({
    required this.costPrice,
    required this.wholesalePrice,
    required this.retailPrice,
    this.distributorPrice,
    this.exportPrice,
    this.currency = 'LKR',
    this.taxPercentage = 0.0,
  });

  ProductPriceModel copyWith({
    double? costPrice,
    double? wholesalePrice,
    double? retailPrice,
    double? distributorPrice,
    double? exportPrice,
    String? currency,
    double? taxPercentage,
  }) {
    return ProductPriceModel(
      costPrice: costPrice ?? this.costPrice,
      wholesalePrice: wholesalePrice ?? this.wholesalePrice,
      retailPrice: retailPrice ?? this.retailPrice,
      distributorPrice: distributorPrice ?? this.distributorPrice,
      exportPrice: exportPrice ?? this.exportPrice,
      currency: currency ?? this.currency,
      taxPercentage: taxPercentage ?? this.taxPercentage,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'costPrice': costPrice,
      'wholesalePrice': wholesalePrice,
      'retailPrice': retailPrice,
      'distributorPrice': distributorPrice,
      'exportPrice': exportPrice,
      'currency': currency,
      'taxPercentage': taxPercentage,
    };
  }

  factory ProductPriceModel.fromJson(Map<String, dynamic> json) {
    return ProductPriceModel(
      costPrice: (json['costPrice'] as num?)?.toDouble() ?? 0.0,
      wholesalePrice: (json['wholesalePrice'] as num?)?.toDouble() ?? 0.0,
      retailPrice: (json['retailPrice'] as num?)?.toDouble() ?? 0.0,
      distributorPrice: (json['distributorPrice'] as num?)?.toDouble(),
      exportPrice: (json['exportPrice'] as num?)?.toDouble(),
      currency: json['currency'] as String? ?? 'LKR',
      taxPercentage: (json['taxPercentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  @override
  List<Object?> get props => [
    costPrice,
    wholesalePrice,
    retailPrice,
    distributorPrice,
    exportPrice,
    currency,
    taxPercentage,
  ];
}