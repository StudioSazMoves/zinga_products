// lib/features/categories/data/services/category_url_builder.dart

/// Enterprise Service for constructing Web URLs for Categories.
class CategoryUrlBuilder {
  // TODO: Move to an environment configuration file in production
  static const String _baseUrl = 'https://www.zingaproducts.com';
  static const String _categoryRoute = '/categories';

  const CategoryUrlBuilder._();

  /// Builds the full user-facing friendly URL.
  static String buildFriendlyUrl(String slug, {String languageCode = 'en'}) {
    if (languageCode == 'en') {
      return '$_baseUrl$_categoryRoute/$slug';
    }
    return '$_baseUrl/$languageCode$_categoryRoute/$slug';
  }

  /// Builds the authoritative Canonical URL for SEO.
  static String buildCanonicalUrl(String slug) {
    return '$_baseUrl$_categoryRoute/$slug';
  }

  /// Builds a deep link for Mobile App integration.
  static String buildAppDeepLink(String categoryId) {
    return 'zinga://category/$categoryId';
  }
}