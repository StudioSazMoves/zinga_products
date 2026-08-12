/// Enterprise Custom Exceptions for the Inventory/Stock Module.
class StockException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const StockException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'StockException(code: $code, message: $message)';
}

class StockValidationException extends StockException {
  final List<String> validationErrors;

  const StockValidationException(super.message, this.validationErrors)
      : super(code: 'VALIDATION_ERROR');
}

class InsufficientStockException extends StockException {
  const InsufficientStockException(super.message)
      : super(code: 'INSUFFICIENT_STOCK');
}

class InvalidTransferException extends StockException {
  const InvalidTransferException(super.message)
      : super(code: 'INVALID_TRANSFER');
}

class StockNotFoundException extends StockException {
  const StockNotFoundException(String id)
      : super('Stock item with ID $id not found.', code: 'NOT_FOUND');
}