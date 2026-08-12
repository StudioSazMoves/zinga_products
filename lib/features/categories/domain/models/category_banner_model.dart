// lib/features/categories/domain/models/category_banner_model.dart

import 'package:equatable/equatable.dart';

/// Immutable Enterprise Banner Model supporting responsive desktop and mobile displays.
class CategoryBannerModel extends Equatable {
  final String bannerId;
  final String desktopUrl;
  final String mobileUrl;
  final String storagePathDesktop;
  final String storagePathMobile;
  final String? altText;
  final String? linkUrl;
  final bool isActive;

  const CategoryBannerModel({
    required this.bannerId,
    required this.desktopUrl,
    required this.mobileUrl,
    required this.storagePathDesktop,
    required this.storagePathMobile,
    this.altText,
    this.linkUrl,
    this.isActive = true,
  });

  CategoryBannerModel copyWith({
    String? bannerId,
    String? desktopUrl,
    String? mobileUrl,
    String? storagePathDesktop,
    String? storagePathMobile,
    String? altText,
    String? linkUrl,
    bool? isActive,
  }) {
    return CategoryBannerModel(
      bannerId: bannerId ?? this.bannerId,
      desktopUrl: desktopUrl ?? this.desktopUrl,
      mobileUrl: mobileUrl ?? this.mobileUrl,
      storagePathDesktop: storagePathDesktop ?? this.storagePathDesktop,
      storagePathMobile: storagePathMobile ?? this.storagePathMobile,
      altText: altText ?? this.altText,
      linkUrl: linkUrl ?? this.linkUrl,
      isActive: isActive ?? this.isActive,
    );
  }

  factory CategoryBannerModel.fromJson(Map<String, dynamic> json) {
    return CategoryBannerModel(
      bannerId: json['bannerId'] as String? ?? '',
      desktopUrl: json['desktopUrl'] as String? ?? '',
      mobileUrl: json['mobileUrl'] as String? ?? '',
      storagePathDesktop: json['storagePathDesktop'] as String? ?? '',
      storagePathMobile: json['storagePathMobile'] as String? ?? '',
      altText: json['altText'] as String?,
      linkUrl: json['linkUrl'] as String?,
      isActive: json['isActive'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bannerId': bannerId,
      'desktopUrl': desktopUrl,
      'mobileUrl': mobileUrl,
      'storagePathDesktop': storagePathDesktop,
      'storagePathMobile': storagePathMobile,
      'altText': altText,
      'linkUrl': linkUrl,
      'isActive': isActive,
    };
  }

  @override
  List<Object?> get props => [
    bannerId,
    desktopUrl,
    mobileUrl,
    storagePathDesktop,
    storagePathMobile,
    altText,
    linkUrl,
    isActive,
  ];
}