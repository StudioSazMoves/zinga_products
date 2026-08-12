// lib/features/categories/domain/models/category_gallery_model.dart

import 'package:equatable/equatable.dart';
import 'category_media_model.dart';

/// Immutable Enterprise Gallery Model for multiple category media assets.
class CategoryGalleryModel extends Equatable {
  final String galleryId;
  final String categoryId;
  final String title;
  final List<CategoryMediaModel> mediaItems;
  final int displayOrder;

  const CategoryGalleryModel({
    required this.galleryId,
    required this.categoryId,
    required this.title,
    required this.mediaItems,
    this.displayOrder = 0,
  });

  CategoryGalleryModel copyWith({
    String? galleryId,
    String? categoryId,
    String? title,
    List<CategoryMediaModel>? mediaItems,
    int? displayOrder,
  }) {
    return CategoryGalleryModel(
      galleryId: galleryId ?? this.galleryId,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      mediaItems: mediaItems ?? this.mediaItems,
      displayOrder: displayOrder ?? this.displayOrder,
    );
  }

  factory CategoryGalleryModel.fromJson(Map<String, dynamic> json) {
    return CategoryGalleryModel(
      galleryId: json['galleryId'] as String? ?? '',
      categoryId: json['categoryId'] as String? ?? '',
      title: json['title'] as String? ?? '',
      mediaItems: (json['mediaItems'] as List<dynamic>?)
          ?.map((e) => CategoryMediaModel.fromJson(e as Map<String, dynamic>))
          .toList() ??
          const [],
      displayOrder: json['displayOrder'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'galleryId': galleryId,
      'categoryId': categoryId,
      'title': title,
      'mediaItems': mediaItems.map((e) => e.toJson()).toList(),
      'displayOrder': displayOrder,
    };
  }

  @override
  List<Object?> get props => [galleryId, categoryId, title, mediaItems, displayOrder];
}