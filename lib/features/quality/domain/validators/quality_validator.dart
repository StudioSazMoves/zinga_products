// lib/features/quality/domain/validators/quality_validator.dart

import '../models/quality_check_model.dart';
import '../../../../features/customers/domain/exceptions/customer_exception.dart';

/// Enterprise Business Logic Validator for Quality Control Inspections.
class QualityValidator {
  const QualityValidator._();

  static void validate(QualityCheckModel inspection) {
    final List<String> errors = [];

    if (inspection.inspectionId.trim().isEmpty) {
      errors.add('Inspection ID cannot be empty.');
    }

    if (inspection.referenceId.trim().isEmpty) {
      errors.add('Reference ID (PO, Order, or Batch) is required.');
    }

    if (inspection.parameters.isEmpty) {
      errors.add('Quality check must contain at least one inspection parameter.');
    }

    for (final param in inspection.parameters) {
      if (param.parameterName.trim().isEmpty) {
        errors.add('Parameter name is missing.');
      }
      if (param.measuredValue < 0) {
        errors.add('Measured value for "${param.parameterName}" cannot be negative.');
      }
    }

    if (inspection.qualityScore < 0.0 || inspection.qualityScore > 100.0) {
      errors.add('Quality score must be between 0 and 100.');
    }

    if (inspection.inspectorName.trim().isEmpty) {
      errors.add('Inspector name is required.');
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Quality inspection validation failed.',
        details: errors,
      );
    }
  }
}