/// Enterprise Custom Exceptions for the Warehouse Module.
/// Ensures that UI layers only receive clean, predictable errors.
class WarehouseException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  const WarehouseException(this.message, {this.code, this.originalError});

  @override
  String toString() => 'WarehouseException(code: $code, message: $message)';
}

class WarehouseValidationException extends WarehouseException {
  final List<String> validationErrors;

  // මෙතන super.message විදිහට වෙනස් කළා 👇
  const WarehouseValidationException(super.message, this.validationErrors)
      : super(code: 'VALIDATION_ERROR');
}

class WarehouseNotFoundException extends WarehouseException {
  const WarehouseNotFoundException(String id)
      : super('Warehouse with ID $id not found.', code: 'NOT_FOUND');
}

class WarehouseAlreadyExistsException extends WarehouseException {
  const WarehouseAlreadyExistsException(String code)
      : super('Warehouse with code $code already exists.', code: 'ALREADY_EXISTS');
}

class WarehouseNetworkException extends WarehouseException {
  // මෙතනත් super.message විදිහට වෙනස් කළා 👇
  const WarehouseNetworkException(super.message)
      : super(code: 'NETWORK_ERROR');
}