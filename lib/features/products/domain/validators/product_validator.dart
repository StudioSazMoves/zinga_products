// lib/features/products/domain/validators/product_validator.dart

import '../models/product_model.dart';
import '../exceptions/product_exception.dart';

/// Enterprise Business Logic Validator for ZINGA PRODUCTS.
class ProductValidator {
  const ProductValidator._();

  /// Validates a product before creation or update.
  /// Throws [ProductValidationException] if rules are violated.
  static void validate(ProductModel product) {
    final List<String> errors = [];

    if (product.productId.trim().isEmpty) {
      errors.add('Product ID cannot be empty.');
    }

    if (product.sku.trim().isEmpty) {
      errors.add('SKU is required for inventory tracking.');
    } else if (product.sku.length < 4) {
      errors.add('SKU must be at least 4 characters long.');
    }

    if (product.productNameEnglish.trim().isEmpty) {
      errors.add('English product name is required for standard operations.');
    }

    if (product.categoryId.trim().isEmpty) {
      errors.add('Product must be assigned to a Category.');
    }

    // Export/Manufacturing validations
    if (product.countryOfOrigin.trim().isEmpty) {
      errors.add('Country of Origin is required for export compliance.');
    }

    if (errors.isNotEmpty) {
      throw ProductValidationException(
        'Product validation failed.',
        details: errors,
      );
    }
  }

  /// Checks if the SKU format matches the company standard (e.g., ZINGA-xxx).
  static bool isValidSkuFormat(String sku) {
    final regex = RegExp(r'^[A-Z0-9\-]+$');
    return regex.hasMatch(sku);
  }
}