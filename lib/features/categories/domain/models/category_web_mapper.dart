// lib/features/categories/data/services/category_web_mapper.dart

import '../../domain/models/category_seo_model.dart';
import 'category_url_builder.dart';

/// Enterprise Mapper for generating Google Rich Results (JSON-LD) and XML Sitemap entries.
class CategoryWebMapper {
  const CategoryWebMapper._();

  /// Maps category SEO data to Google's JSON-LD Structured Data format (CollectionPage).
  static Map<String, dynamic> toJsonLd({
    required CategorySeoModel seoModel,
    required String categoryName,
    String? categoryImageUrl,
  }) {
    final String fullUrl = seoModel.canonicalUrl ?? CategoryUrlBuilder.buildCanonicalUrl(seoModel.friendlyUrlSlug);

    final Map<String, dynamic> jsonLd = {
      '@context': 'https://schema.org',
      '@type': 'CollectionPage',
      'url': fullUrl,
      'name': seoModel.seoTitle.isNotEmpty ? seoModel.seoTitle : categoryName,
      'description': seoModel.seoDescription,
    };

    if (categoryImageUrl != null || seoModel.openGraphImageUrl != null) {
      jsonLd['image'] = seoModel.openGraphImageUrl ?? categoryImageUrl;
    }

    return jsonLd;
  }

  /// Maps category data to an XML Sitemap standard `<url>` node string.
  static String toXmlSitemapEntry({
    required CategorySeoModel seoModel,
    required DateTime lastModifiedDate,
    String changeFrequency = 'weekly',
    double priority = 0.8,
  }) {
    final String fullUrl = seoModel.canonicalUrl ?? CategoryUrlBuilder.buildCanonicalUrl(seoModel.friendlyUrlSlug);
    final String lastMod = lastModifiedDate.toIso8601String().split('T').first; // YYYY-MM-DD

    return '''
  <url>
    <loc>$fullUrl</loc>
    <lastmod>$lastMod</lastmod>
    <changefreq>$changeFrequency</changefreq>
    <priority>$priority</priority>
  </url>''';
  }
}