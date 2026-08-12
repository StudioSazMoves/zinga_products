// lib/features/products/domain/exceptions/product_exception.dart

/// Base exception for all product-related errors in the enterprise ERP.
class ProductException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const ProductException(this.message, {this.code, this.details});

  @override
  String toString() => 'ProductException: $message (Code: $code)';
}

/// Thrown when product data fails business logic validation.
class ProductValidationException extends ProductException {
  const ProductValidationException(super.message, {super.details})
      : super(code: 'VALIDATION_ERROR');
}

/// Thrown when a requested product is not found in cache or remote DB.
class ProductNotFoundException extends ProductException {
  const ProductNotFoundException(String productId)
      : super('Product not found with ID: $productId', code: 'NOT_FOUND');
}

/// Thrown when offline sync fails or network is unreachable.
class ProductSyncException extends ProductException {
  const ProductSyncException(super.message) : super(code: 'SYNC_ERROR');
}