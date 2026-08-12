// lib/features/products/domain/models/media/product_gallery_model.dart

import 'package:equatable/equatable.dart';
import 'product_image_model.dart';

/// Manages the complete visual gallery of a product including standard and 360 images.
class ProductGalleryModel extends Equatable {
  final ProductImageModel? mainImage;
  final List<ProductImageModel> galleryImages;
  final List<ProductImageModel> images360; // Prepared for future 360-degree views

  const ProductGalleryModel({
    this.mainImage,
    this.galleryImages = const [],
    this.images360 = const [],
  });

  ProductGalleryModel copyWith({
    ProductImageModel? mainImage,
    List<ProductImageModel>? galleryImages,
    List<ProductImageModel>? images360,
  }) {
    return ProductGalleryModel(
      mainImage: mainImage ?? this.mainImage,
      galleryImages: galleryImages ?? this.galleryImages,
      images360: images360 ?? this.images360,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mainImage': mainImage?.toJson(),
      'galleryImages': galleryImages.map((e) => e.toJson()).toList(),
      'images360': images360.map((e) => e.toJson()).toList(),
    };
  }

  factory ProductGalleryModel.fromJson(Map<String, dynamic> json) {
    return ProductGalleryModel(
      mainImage: json['mainImage'] != null
          ? ProductImageModel.fromJson(json['mainImage'] as Map<String, dynamic>)
          : null,
      galleryImages: (json['galleryImages'] as List<dynamic>?)
          ?.map((e) => ProductImageModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
      images360: (json['images360'] as List<dynamic>?)
          ?.map((e) => ProductImageModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [mainImage, galleryImages, images360];
}