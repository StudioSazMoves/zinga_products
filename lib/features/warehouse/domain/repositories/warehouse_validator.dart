import '../models/warehouse_model.dart';
import '../models/warehouse_constants.dart';
import 'warehouse_exception.dart';

/// Enterprise Validator for Warehouse Entities.
/// Validates constraints before passing data to the repository layer.
class WarehouseValidator {
  WarehouseValidator._(); // Prevent instantiation

  /// Validates the [WarehouseModel] and throws [WarehouseValidationException] if invalid.
  static void validate(WarehouseModel warehouse) {
    List<String> errors = [];

    // Code Validation
    if (warehouse.code.trim().isEmpty) {
      errors.add('Warehouse code cannot be empty.');
    } else if (warehouse.code.length > WarehouseConstants.maxWarehouseCodeLength) {
      errors.add('Warehouse code exceeds maximum length of ${WarehouseConstants.maxWarehouseCodeLength}.');
    }

    // Name Validation
    if (warehouse.name.trim().isEmpty) {
      errors.add('Warehouse name cannot be empty.');
    } else if (warehouse.name.length > WarehouseConstants.maxWarehouseNameLength) {
      errors.add('Warehouse name exceeds maximum length of ${WarehouseConstants.maxWarehouseNameLength}.');
    }

    // Email Validation (If provided)
    if (warehouse.email != null && warehouse.email!.isNotEmpty) {
      final emailRegex = RegExp(WarehouseConstants.emailRegex);
      if (!emailRegex.hasMatch(warehouse.email!)) {
        errors.add('Invalid email format.');
      }
    }

    // GPS Validation
    if (warehouse.location.gpsLatitude != null) {
      if (warehouse.location.gpsLatitude! < -90 || warehouse.location.gpsLatitude! > 90) {
        errors.add('Latitude must be between -90 and 90.');
      }
    }

    if (warehouse.location.gpsLongitude != null) {
      if (warehouse.location.gpsLongitude! < -180 || warehouse.location.gpsLongitude! > 180) {
        errors.add('Longitude must be between -180 and 180.');
      }
    }

    // Capacity Validation
    if (warehouse.storageCapacity < 0) {
      errors.add('Storage capacity cannot be negative.');
    }

    if (errors.isNotEmpty) {
      throw WarehouseValidationException('Warehouse validation failed.', errors);
    }
  }
}