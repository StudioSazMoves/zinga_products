// lib/features/categories/data/services/category_meta_service.dart

import '../../domain/models/category_seo_model.dart';
import 'category_url_builder.dart';

/// Enterprise Service for generating HTML Meta Tags for SSR (Server-Side Rendering) or Web platforms.
class CategoryMetaService {
  const CategoryMetaService._();

  /// Generates a map of HTML meta attributes for injection into the document head.
  static Map<String, String> generateMetaTags(CategorySeoModel seoModel) {
    final Map<String, String> metaTags = {};
    final String fullUrl = seoModel.canonicalUrl ?? CategoryUrlBuilder.buildCanonicalUrl(seoModel.friendlyUrlSlug);

    // Standard SEO Tags
    metaTags['title'] = seoModel.seoTitle;
    metaTags['description'] = seoModel.seoDescription;
    if (seoModel.keywords.isNotEmpty) {
      metaTags['keywords'] = seoModel.keywords.join(', ');
    }

    // Open Graph (Facebook, LinkedIn, WhatsApp)
    metaTags['og:type'] = 'website';
    metaTags['og:url'] = fullUrl;
    metaTags['og:title'] = seoModel.seoTitle;
    metaTags['og:description'] = seoModel.seoDescription;
    metaTags['og:site_name'] = 'ZINGA PRODUCTS';
    if (seoModel.openGraphImageUrl != null) {
      metaTags['og:image'] = seoModel.openGraphImageUrl!;
    }

    // Twitter Cards
    metaTags['twitter:card'] = seoModel.twitterCardType;
    metaTags['twitter:url'] = fullUrl;
    metaTags['twitter:title'] = seoModel.seoTitle;
    metaTags['twitter:description'] = seoModel.seoDescription;
    if (seoModel.openGraphImageUrl != null) {
      metaTags['twitter:image'] = seoModel.openGraphImageUrl!;
    }

    return metaTags;
  }
}