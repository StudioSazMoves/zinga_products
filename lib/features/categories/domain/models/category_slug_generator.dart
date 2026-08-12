// lib/features/categories/data/services/category_slug_generator.dart

/// Enterprise Utility for generating SEO-friendly URL slugs.
class CategorySlugGenerator {
  const CategorySlugGenerator._();

  /// Generates a clean, lowercase, hyphen-separated slug from a category name.
  /// Example: "Men's Running Shoes!" -> "mens-running-shoes"
  static String generateSlug(String categoryName, {String? uniqueSuffix}) {
    if (categoryName.trim().isEmpty) return 'untitled-category';

    // 1. Convert to lowercase
    String slug = categoryName.toLowerCase().trim();

    // 2. Replace spaces and underscores with hyphens
    slug = slug.replaceAll(RegExp(r'[\s_]+'), '-');

    // 3. Remove all non-alphanumeric characters (except hyphens)
    slug = slug.replaceAll(RegExp(r'[^a-z0-9\-]+'), '');

    // 4. Remove multiple consecutive hyphens
    slug = slug.replaceAll(RegExp(r'\-+'), '-');

    // 5. Trim hyphens from start and end
    slug = slug.replaceAll(RegExp(r'^-+|-+$'), '');

    // Append unique suffix if provided (useful for avoiding duplicates)
    if (uniqueSuffix != null && uniqueSuffix.isNotEmpty) {
      slug = '$slug-$uniqueSuffix';
    }

    return slug.isEmpty ? 'category' : slug;
  }
}