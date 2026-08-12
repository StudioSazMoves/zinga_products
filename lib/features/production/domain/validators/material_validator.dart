// lib/features/production/domain/validators/material_validator.dart

import '../models/material_issue_model.dart';
import '../models/material_return_model.dart';
import '../../../../features/customers/domain/exceptions/customer_exception.dart';

/// Enterprise Business Logic Validator for Material Issues and Returns in Manufacturing.
class MaterialValidator {
  const MaterialValidator._();

  static void validateMaterialIssue(MaterialIssueModel issue) {
    final List<String> errors = [];

    if (issue.issueId.trim().isEmpty) {
      errors.add('Material Issue ID cannot be empty.');
    }

    if (issue.productionOrderId.trim().isEmpty) {
      errors.add('Production Order ID is required for material issuance.');
    }

    if (issue.warehouseId.trim().isEmpty) {
      errors.add('Source Warehouse ID is required.');
    }

    if (issue.items.isEmpty) {
      errors.add('Material issue must contain at least one raw material item.');
    }

    for (final item in issue.items) {
      if (item.rawMaterialId.trim().isEmpty) {
        errors.add('Raw material ID is missing for item "${item.materialName}".');
      }
      if (item.quantityIssued <= 0) {
        errors.add('Issued quantity for "${item.materialName}" must be greater than zero.');
      }
      if (item.quantityConsumed < 0) {
        errors.add('Consumed quantity cannot be negative for "${item.materialName}".');
      }
      if (item.quantityWasted < 0) {
        errors.add('Wasted quantity cannot be negative for "${item.materialName}".');
      }
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Material issue validation failed.',
        details: errors,
      );
    }
  }

  static void validateMaterialReturn(MaterialReturnModel returnModel) {
    final List<String> errors = [];

    if (returnModel.returnId.trim().isEmpty) {
      errors.add('Material Return ID cannot be empty.');
    }

    if (returnModel.productionOrderId.trim().isEmpty) {
      errors.add('Production Order ID is required for material return.');
    }

    if (returnModel.warehouseId.trim().isEmpty) {
      errors.add('Destination Warehouse ID is required.');
    }

    if (returnModel.items.isEmpty) {
      errors.add('Material return must contain at least one item.');
    }

    for (final item in returnModel.items) {
      if (item.rawMaterialId.trim().isEmpty) {
        errors.add('Raw material ID is missing for return item "${item.materialName}".');
      }
      if (item.quantityReturned <= 0) {
        errors.add('Returned quantity for "${item.materialName}" must be greater than zero.');
      }
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Material return validation failed.',
        details: errors,
      );
    }
  }
}