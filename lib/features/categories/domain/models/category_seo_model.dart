// lib/features/categories/domain/models/category_seo_model.dart

import 'package:equatable/equatable.dart';

/// Enterprise SEO Model for Categories.
/// Supports Canonical URLs, Open Graph, Twitter Cards, and Future Multi-Language SEO.
class CategorySeoModel extends Equatable {
  final String seoTitle;
  final String seoDescription;
  final List<String> keywords;
  final String friendlyUrlSlug;
  final String? canonicalUrl;

  // Social Media & Sharing (Open Graph / Twitter)
  final String? openGraphImageUrl;
  final String twitterCardType; // e.g., 'summary_large_image'

  // Future Multi-Language Support (e.g., {'si': {'title': '...', 'desc': '...'}})
  final Map<String, Map<String, String>> translations;

  const CategorySeoModel({
    required this.seoTitle,
    required this.seoDescription,
    this.keywords = const [],
    required this.friendlyUrlSlug,
    this.canonicalUrl,
    this.openGraphImageUrl,
    this.twitterCardType = 'summary_large_image',
    this.translations = const {},
  });

  CategorySeoModel copyWith({
    String? seoTitle,
    String? seoDescription,
    List<String>? keywords,
    String? friendlyUrlSlug,
    String? canonicalUrl,
    bool clearCanonicalUrl = false,
    String? openGraphImageUrl,
    bool clearOpenGraphImageUrl = false,
    String? twitterCardType,
    Map<String, Map<String, String>>? translations,
  }) {
    return CategorySeoModel(
      seoTitle: seoTitle ?? this.seoTitle,
      seoDescription: seoDescription ?? this.seoDescription,
      keywords: keywords ?? this.keywords,
      friendlyUrlSlug: friendlyUrlSlug ?? this.friendlyUrlSlug,
      canonicalUrl: clearCanonicalUrl ? null : (canonicalUrl ?? this.canonicalUrl),
      openGraphImageUrl: clearOpenGraphImageUrl ? null : (openGraphImageUrl ?? this.openGraphImageUrl),
      twitterCardType: twitterCardType ?? this.twitterCardType,
      translations: translations ?? this.translations,
    );
  }

  factory CategorySeoModel.fromJson(Map<String, dynamic> json) {
    return CategorySeoModel(
      seoTitle: json['seoTitle'] as String? ?? '',
      seoDescription: json['seoDescription'] as String? ?? '',
      keywords: (json['keywords'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      friendlyUrlSlug: json['friendlyUrlSlug'] as String? ?? '',
      canonicalUrl: json['canonicalUrl'] as String?,
      openGraphImageUrl: json['openGraphImageUrl'] as String?,
      twitterCardType: json['twitterCardType'] as String? ?? 'summary_large_image',
      translations: (json['translations'] as Map<String, dynamic>?)?.map(
            (key, value) => MapEntry(
          key,
          Map<String, String>.from(value as Map),
        ),
      ) ??
          const {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'seoTitle': seoTitle,
      'seoDescription': seoDescription,
      'keywords': keywords,
      'friendlyUrlSlug': friendlyUrlSlug,
      'canonicalUrl': canonicalUrl,
      'openGraphImageUrl': openGraphImageUrl,
      'twitterCardType': twitterCardType,
      'translations': translations,
    };
  }

  @override
  List<Object?> get props => [
    seoTitle,
    seoDescription,
    keywords,
    friendlyUrlSlug,
    canonicalUrl,
    openGraphImageUrl,
    twitterCardType,
    translations,
  ];
}