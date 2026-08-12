// lib/features/purchase_orders/domain/validators/purchase_order_validator.dart

import '../models/purchase_order_model.dart';
import '../../../../features/customers/domain/exceptions/customer_exception.dart'; // Reuse standard exception or create PO exception

/// Enterprise Validator for Purchase Orders.
class PurchaseOrderValidator {
  const PurchaseOrderValidator._();

  static void validate(PurchaseOrderModel po) {
    final List<String> errors = [];

    if (po.poId.trim().isEmpty) {
      errors.add('Purchase Order ID is required.');
    }

    if (po.poNumber.trim().isEmpty) {
      errors.add('PO Number is required.');
    }

    if (po.supplierId.trim().isEmpty) {
      errors.add('A valid Supplier must be associated with the Purchase Order.');
    }

    if (po.items.isEmpty) {
      errors.add('Purchase Order must contain at least one item.');
    }

    for (final item in po.items) {
      if (item.quantityOrdered <= 0) {
        errors.add('Item "${item.itemName}" must have a quantity greater than zero.');
      }
      if (item.unitPrice < 0) {
        errors.add('Item "${item.itemName}" cannot have a negative unit price.');
      }
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Purchase Order validation failed.',
        details: errors,
      );
    }
  }
}