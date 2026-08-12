// lib/features/production/domain/validators/batch_validator.dart

import '../models/production_batch_model.dart';
import '../models/lot_tracking_model.dart';
import '../../../../features/customers/domain/exceptions/customer_exception.dart';

/// Enterprise Business Validator for Production Batches, Lot Tracking, and Recall Compliance.
class BatchValidator {
  const BatchValidator._();

  static void validateBatch(ProductionBatchModel batch) {
    final List<String> errors = [];

    if (batch.batchId.trim().isEmpty) {
      errors.add('Batch ID cannot be empty.');
    }

    if (batch.batchNumber.trim().isEmpty) {
      errors.add('Batch Number is required for tracking.');
    }

    if (batch.productId.trim().isEmpty) {
      errors.add('Product ID is required.');
    }

    if (batch.quantity <= 0) {
      errors.add('Batch quantity must be greater than zero.');
    }

    if (batch.expiryDate.isBefore(batch.manufacturingDate)) {
      errors.add('Expiry date cannot be earlier than manufacturing date.');
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Production batch validation failed.',
        details: errors,
      );
    }
  }

  static void validateLot(LotTrackingModel lot) {
    final List<String> errors = [];

    if (lot.lotId.trim().isEmpty) {
      errors.add('Lot ID cannot be empty.');
    }

    if (lot.lotNumber.trim().isEmpty) {
      errors.add('Lot Number is required.');
    }

    if (lot.materialId.trim().isEmpty) {
      errors.add('Raw material ID is required.');
    }

    if (lot.initialQuantity <= 0) {
      errors.add('Initial lot quantity must be greater than zero.');
    }

    if (lot.remainingQuantity < 0 || lot.remainingQuantity > lot.initialQuantity) {
      errors.add('Remaining quantity is invalid.');
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Lot tracking validation failed.',
        details: errors,
      );
    }
  }
}