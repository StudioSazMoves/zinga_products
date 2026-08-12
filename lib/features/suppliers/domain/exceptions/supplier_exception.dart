// lib/features/suppliers/domain/exceptions/supplier_exception.dart

/// Base exception for all supplier-related errors in the enterprise ERP.
class SupplierException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const SupplierException(this.message, {this.code, this.details});

  @override
  String toString() => 'SupplierException: $message (Code: $code)';
}

/// Thrown when supplier data fails business logic validation.
class SupplierValidationException extends SupplierException {
  const SupplierValidationException(super.message, {super.details})
      : super(code: 'VALIDATION_ERROR');
}

/// Thrown when a requested supplier is not found in cache or remote DB.
class SupplierNotFoundException extends SupplierException {
  const SupplierNotFoundException(String supplierId)
      : super('Supplier not found with ID: $supplierId', code: 'NOT_FOUND');
}

/// Thrown when offline sync fails or network is unreachable.
class SupplierSyncException extends SupplierException {
  const SupplierSyncException(super.message) : super(code: 'SYNC_ERROR');
}