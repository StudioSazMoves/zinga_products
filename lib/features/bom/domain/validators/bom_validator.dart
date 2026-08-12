// lib/features/bom/domain/validators/bom_validator.dart

import '../models/bom_model.dart';
import '../../../../features/customers/domain/exceptions/customer_exception.dart';

/// Enterprise Business Logic Validator for Bill of Materials (BOM).
class BomValidator {
  const BomValidator._();

  static void validate(BomModel bom) {
    final List<String> errors = [];

    if (bom.bomId.trim().isEmpty) {
      errors.add('BOM ID cannot be empty.');
    }

    if (bom.bomCode.trim().isEmpty) {
      errors.add('BOM Code is required for manufacturing tracking.');
    }

    if (bom.productId.trim().isEmpty) {
      errors.add('Associated Product ID is required.');
    }

    if (bom.productName.trim().isEmpty) {
      errors.add('Product Name is required.');
    }

    if (bom.items.isEmpty) {
      errors.add('A Bill of Materials must contain at least one raw material item.');
    }

    for (final item in bom.items) {
      if (item.rawMaterialId.trim().isEmpty) {
        errors.add('Raw Material ID is missing for item "${item.materialName}".');
      }
      if (item.quantity <= 0) {
        errors.add('Quantity for raw material "${item.materialName}" must be greater than zero.');
      }
      if (item.wastePercentage < 0 || item.wastePercentage > 100) {
        errors.add('Waste percentage for "${item.materialName}" must be between 0 and 100.');
      }
    }

    if (bom.estimatedCost < 0) {
      errors.add('Estimated Cost cannot be negative.');
    }

    if (bom.estimatedProductionTime < 0) {
      errors.add('Estimated Production Time cannot be negative.');
    }

    if (bom.expiryDate != null && bom.expiryDate!.isBefore(bom.effectiveDate)) {
      errors.add('Expiry Date cannot be earlier than the Effective Date.');
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Bill of Materials validation failed.',
        details: errors,
      );
    }
  }
}