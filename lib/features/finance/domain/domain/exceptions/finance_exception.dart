// lib/features/finance/domain/exceptions/finance_exception.dart

/// Base enterprise exception for Finance and Accounting module errors.
abstract class FinanceException implements Exception {
  final String message;
  final String? code;

  const FinanceException(this.message, {this.code});

  @override
  String toString() => 'FinanceException: $message ${code != null ? '(Code: $code)' : ''}';
}

class FinanceValidationException extends FinanceException {
  final List<String> details;

  const FinanceValidationException(super.message, {this.details = const []})
      : super(code: 'VALIDATION_ERROR');

  @override
  String toString() => 'FinanceValidationException: $message Details: $details';
}

class FinanceNotFoundException extends FinanceException {
  const FinanceNotFoundException(super.message) : super(code: 'NOT_FOUND');
}

class FinanceSyncException extends FinanceException {
  const FinanceSyncException(super.message) : super(code: 'SYNC_ERROR');
}