// lib/features/customers/domain/exceptions/customer_exception.dart

/// Base exception for all customer-related errors in the enterprise ERP.
class CustomerException implements Exception {
  final String message;
  final String? code;
  final dynamic details;

  const CustomerException(this.message, {this.code, this.details});

  @override
  String toString() => 'CustomerException: $message (Code: $code)';
}

/// Thrown when customer data fails business logic validation.
class CustomerValidationException extends CustomerException {
  const CustomerValidationException(super.message, {super.details})
      : super(code: 'VALIDATION_ERROR');
}

/// Thrown when a requested customer is not found in cache or remote DB.
class CustomerNotFoundException extends CustomerException {
  const CustomerNotFoundException(String customerId)
      : super('Customer not found with ID: $customerId', code: 'NOT_FOUND');
}

/// Thrown when offline sync fails or network is unreachable.
class CustomerSyncException extends CustomerException {
  const CustomerSyncException(super.message) : super(code: 'SYNC_ERROR');
}