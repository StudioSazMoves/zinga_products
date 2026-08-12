// lib/features/products/domain/models/media/product_video_model.dart

import 'package:equatable/equatable.dart';

/// Represents promotional or instructional video links for the product.
class ProductVideoModel extends Equatable {
  final String videoId;
  final String url; // External link (YouTube/Vimeo) or Cloud Storage URL
  final String? thumbnailUrl;
  final String title;
  final int displayOrder;

  const ProductVideoModel({
    required this.videoId,
    required this.url,
    this.thumbnailUrl,
    this.title = '',
    this.displayOrder = 0,
  });

  ProductVideoModel copyWith({
    String? videoId,
    String? url,
    String? thumbnailUrl,
    String? title,
    int? displayOrder,
  }) {
    return ProductVideoModel(
      videoId: videoId ?? this.videoId,
      url: url ?? this.url,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      title: title ?? this.title,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'videoId': videoId,
      'url': url,
      'thumbnailUrl': thumbnailUrl,
      'title': title,
      'displayOrder': displayOrder,
    };
  }

  factory ProductVideoModel.fromJson(Map<String, dynamic> json) {
    return ProductVideoModel(
      videoId: json['videoId'] as String? ?? '',
      url: json['url'] as String? ?? '',
      thumbnailUrl: json['thumbnailUrl'] as String?,
      title: json['title'] as String? ?? '',
      displayOrder: json['displayOrder'] as int? ?? 0,
    );
  }

  @override
  List<Object?> get props => [
    videoId,
    url,
    thumbnailUrl,
    title,
    displayOrder,
  ];
}