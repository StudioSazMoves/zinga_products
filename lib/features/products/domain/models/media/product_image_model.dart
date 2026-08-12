// lib/features/products/domain/models/media/product_image_model.dart

import 'package:equatable/equatable.dart';

/// Represents a single cloud-hosted product image with thumbnail support.
class ProductImageModel extends Equatable {
  final String imageId;
  final String url;
  final String thumbnailUrl;
  final String altText;
  final bool isMain;
  final int displayOrder;

  const ProductImageModel({
    required this.imageId,
    required this.url,
    required this.thumbnailUrl,
    this.altText = '',
    this.isMain = false,
    this.displayOrder = 0,
  });

  ProductImageModel copyWith({
    String? imageId,
    String? url,
    String? thumbnailUrl,
    String? altText,
    bool? isMain,
    int? displayOrder,
  }) {
    return ProductImageModel(
      imageId: imageId ?? this.imageId,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      altText: altText ?? this.altText,
      isMain: isMain ?? this.isMain,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'imageId': imageId,
      'url': url,
      'thumbnailUrl': thumbnailUrl,
      'altText': altText,
      'isMain': isMain,
      'displayOrder': displayOrder,
    };
  }

  factory ProductImageModel.fromJson(Map<String, dynamic> json) {
    return ProductImageModel(
      imageId: json['imageId'] as String? ?? '',
      url: json['url'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String? ?? '',
      altText: json['altText'] as String? ?? '',
      isMain: json['isMain'] as bool? ?? false,
      displayOrder: json['displayOrder'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    imageId,
    url,
    thumbnailUrl,
    altText,
    isMain,
    displayOrder,
  ];
}