// lib/features/sales/domain/exceptions/sale_exception.dart

/// Base enterprise exception for Sales and Invoicing module errors.
abstract class SaleException implements Exception {
  final String message;
  final String? code;

  const SaleException(this.message, {this.code});

  @override
  String toString() => 'SaleException: $message ${code != null ? '(Code: $code)' : ''}';
}

class SaleValidationException extends SaleException {
  final List<String> details;

  const SaleValidationException(super.message, {this.details = const []})
      : super(code: 'VALIDATION_ERROR');

  @override
  String toString() => 'SaleValidationException: $message Details: $details';
}

class SaleNotFoundException extends SaleException {
  const SaleNotFoundException(super.message) : super(code: 'NOT_FOUND');
}

class SaleSyncException extends SaleException {
  const SaleSyncException(super.message) : super(code: 'SYNC_ERROR');
}