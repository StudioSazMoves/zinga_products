// lib/features/products/domain/models/product_barcode_model.dart

import 'package:equatable/equatable.dart';

/// Represents a barcode associated with a product or variant.
class ProductBarcodeModel extends Equatable {
  final String barcodeType; // e.g., EAN-13, UPC-A, QR
  final String barcodeValue;

  const ProductBarcodeModel({
    required this.barcodeType,
    required this.barcodeValue,
  });

  ProductBarcodeModel copyWith({
    String? barcodeType,
    String? barcodeValue,
  }) {
    return ProductBarcodeModel(
      barcodeType: barcodeType ?? this.barcodeType,
      barcodeValue: barcodeValue ?? this.barcodeValue,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'barcodeType': barcodeType,
      'barcodeValue': barcodeValue,
    };
  }

  factory ProductBarcodeModel.fromJson(Map<String, dynamic> json) {
    return ProductBarcodeModel(
      barcodeType: json['barcodeType'] as String? ?? '',
      barcodeValue: json['barcodeValue'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [barcodeType, barcodeValue];
}