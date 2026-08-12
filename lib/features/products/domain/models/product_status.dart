// lib/features/products/domain/models/product_status.dart

/// Represents the lifecycle status of an enterprise product.
enum ProductStatus {
  draft,
  active,
  inactive,
  archived,
  outOfStock,
  discontinued;

  /// Converts the enum to a JSON string.
  String toJson() => name;

  /// Parses the enum from a JSON string.
  static ProductStatus fromJson(String json) {
    return ProductStatus.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => ProductStatus.draft,
    );
  }
}