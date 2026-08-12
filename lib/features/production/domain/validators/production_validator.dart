// lib/features/production/domain/validators/production_validator.dart

import '../models/production_order_model.dart';
import '../../../../features/customers/domain/exceptions/customer_exception.dart';

/// Enterprise Business Logic Validator for Production Orders and Scheduling.
class ProductionValidator {
  const ProductionValidator._();

  static void validate(ProductionOrderModel order) {
    final List<String> errors = [];

    if (order.orderId.trim().isEmpty) {
      errors.add('Production Order ID cannot be empty.');
    }

    if (order.orderNumber.trim().isEmpty) {
      errors.add('Order Number is required.');
    }

    if (order.recipeId.trim().isEmpty) {
      errors.add('Associated Recipe ID is required.');
    }

    if (order.productId.trim().isEmpty) {
      errors.add('Finished Goods Product ID is required.');
    }

    if (order.targetQuantity <= 0) {
      errors.add('Target production quantity must be greater than zero.');
    }

    if (order.batchNumber.trim().isEmpty) {
      errors.add('Finished goods batch number is required.');
    }

    if (order.schedule.plannedEndDate.isBefore(order.schedule.plannedStartDate)) {
      errors.add('Planned end date cannot be earlier than planned start date.');
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Production order validation failed.',
        details: errors,
      );
    }
  }
}