// lib/features/products/domain/models/product_model.dart

import 'package:equatable/equatable.dart';
import 'product_status.dart';
import 'product_constants.dart';
import 'product_variant_model.dart';

/// Master Enterprise Product Model for ZINGA PRODUCTS.
class ProductModel extends Equatable {
  final String productId;
  final String productCode;
  final String sku;
  final String productNameEnglish;
  final String? productNameSinhala;
  final String? productNameTamil;
  final String? scientificName; // Crucial for Herbal Products
  final String brand;
  final String categoryId;
  final String? subCategoryId;

  // Product Details
  final String description;
  final String? shortDescription;
  final List<String> ingredients;
  final List<String> benefits;
  final String? directions;
  final String? warnings;
  final String? storageInstructions;

  // Manufacturing Info
  final String countryOfOrigin;
  final String manufacturer;

  // Variants (Handles pricing, sizes, and stock per size)
  final List<ProductVariantModel> variants;

  // Metadata
  final ProductStatus status;
  final String createdBy;
  final String? updatedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const ProductModel({
    required this.productId,
    required this.productCode,
    required this.sku,
    required this.productNameEnglish,
    this.productNameSinhala,
    this.productNameTamil,
    this.scientificName,
    this.brand = ProductConstants.defaultBrand,
    required this.categoryId,
    this.subCategoryId,
    required this.description,
    this.shortDescription,
    this.ingredients = const [],
    this.benefits = const [],
    this.directions,
    this.warnings,
    this.storageInstructions,
    this.countryOfOrigin = ProductConstants.defaultCountryOfOrigin,
    this.manufacturer = ProductConstants.defaultManufacturer,
    this.variants = const [],
    this.status = ProductStatus.draft,
    required this.createdBy,
    this.updatedBy,
    required this.createdDate,
    this.updatedDate,
  });

  ProductModel copyWith({
    String? productId,
    String? productCode,
    String? sku,
    String? productNameEnglish,
    String? productNameSinhala,
    String? productNameTamil,
    String? scientificName,
    String? brand,
    String? categoryId,
    String? subCategoryId,
    String? description,
    String? shortDescription,
    List<String>? ingredients,
    List<String>? benefits,
    String? directions,
    String? warnings,
    String? storageInstructions,
    String? countryOfOrigin,
    String? manufacturer,
    List<ProductVariantModel>? variants,
    ProductStatus? status,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return ProductModel(
      productId: productId ?? this.productId,
      productCode: productCode ?? this.productCode,
      sku: sku ?? this.sku,
      productNameEnglish: productNameEnglish ?? this.productNameEnglish,
      productNameSinhala: productNameSinhala ?? this.productNameSinhala,
      productNameTamil: productNameTamil ?? this.productNameTamil,
      scientificName: scientificName ?? this.scientificName,
      brand: brand ?? this.brand,
      categoryId: categoryId ?? this.categoryId,
      subCategoryId: subCategoryId ?? this.subCategoryId,
      description: description ?? this.description,
      shortDescription: shortDescription ?? this.shortDescription,
      ingredients: ingredients ?? this.ingredients,
      benefits: benefits ?? this.benefits,
      directions: directions ?? this.directions,
      warnings: warnings ?? this.warnings,
      storageInstructions: storageInstructions ?? this.storageInstructions,
      countryOfOrigin: countryOfOrigin ?? this.countryOfOrigin,
      manufacturer: manufacturer ?? this.manufacturer,
      variants: variants ?? this.variants,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productCode': productCode,
      'sku': sku,
      'productNameEnglish': productNameEnglish,
      'productNameSinhala': productNameSinhala,
      'productNameTamil': productNameTamil,
      'scientificName': scientificName,
      'brand': brand,
      'categoryId': categoryId,
      'subCategoryId': subCategoryId,
      'description': description,
      'shortDescription': shortDescription,
      'ingredients': ingredients,
      'benefits': benefits,
      'directions': directions,
      'warnings': warnings,
      'storageInstructions': storageInstructions,
      'countryOfOrigin': countryOfOrigin,
      'manufacturer': manufacturer,
      'variants': variants.map((v) => v.toJson()).toList(),
      'status': status.toJson(),
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: json['productId'] as String? ?? '',
      productCode: json['productCode'] as String? ?? '',
      sku: json['sku'] as String? ?? '',
      productNameEnglish: json['productNameEnglish'] as String? ?? '',
      productNameSinhala: json['productNameSinhala'] as String?,
      productNameTamil: json['productNameTamil'] as String?,
      scientificName: json['scientificName'] as String?,
      brand: json['brand'] as String? ?? ProductConstants.defaultBrand,
      categoryId: json['categoryId'] as String? ?? '',
      subCategoryId: json['subCategoryId'] as String?,
      description: json['description'] as String? ?? '',
      shortDescription: json['shortDescription'] as String?,
      ingredients: (json['ingredients'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      benefits: (json['benefits'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      directions: json['directions'] as String?,
      warnings: json['warnings'] as String?,
      storageInstructions: json['storageInstructions'] as String?,
      countryOfOrigin: json['countryOfOrigin'] as String? ?? ProductConstants.defaultCountryOfOrigin,
      manufacturer: json['manufacturer'] as String? ?? ProductConstants.defaultManufacturer,
      variants: (json['variants'] as List<dynamic>?)
          ?.map((v) => ProductVariantModel.fromJson(v as Map<String, dynamic>))
          .toList() ??
          [],
      status: json['status'] != null ? ProductStatus.fromJson(json['status'] as String) : ProductStatus.draft,
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String?,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
    productId,
    productCode,
    sku,
    productNameEnglish,
    productNameSinhala,
    productNameTamil,
    scientificName,
    brand,
    categoryId,
    subCategoryId,
    description,
    shortDescription,
    ingredients,
    benefits,
    directions,
    warnings,
    storageInstructions,
    countryOfOrigin,
    manufacturer,
    variants,
    status,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}