// lib/features/sales/domain/validators/sale_validator.dart

import '../models/sale_model.dart';
import '../models/sale_status.dart';
import '../exceptions/sale_exception.dart';

/// Enterprise Business Logic Validator for Sales, Invoices, and Transactions.
class SaleValidator {
  const SaleValidator._();

  static void validate(SaleModel sale) {
    final List<String> errors = [];

    if (sale.saleId.trim().isEmpty) {
      errors.add('Sale ID cannot be empty.');
    }

    if (sale.invoiceNumber.trim().isEmpty) {
      errors.add('Invoice Number is required for traceability.');
    }

    if (sale.customerId.trim().isEmpty) {
      errors.add('Customer ID is required.');
    }

    if (sale.branchId.trim().isEmpty) {
      errors.add('Branch ID is required.');
    }

    if (sale.warehouseId.trim().isEmpty) {
      errors.add('Warehouse ID is required for stock deduction.');
    }

    if (sale.items.isEmpty) {
      errors.add('Sale invoice must contain at least one item.');
    }

    for (final item in sale.items) {
      if (item.productId.trim().isEmpty) {
        errors.add('Product ID is missing for item "${item.productName}".');
      }
      if (item.quantity <= 0) {
        errors.add('Quantity for "${item.productName}" must be greater than zero.');
      }
      if (item.unitPrice < 0) {
        errors.add('Unit price for "${item.productName}" cannot be negative.');
      }
    }

    if (sale.grandTotal < 0) {
      errors.add('Grand total cannot be negative.');
    }

    if (sale.paidAmount < 0) {
      errors.add('Paid amount cannot be negative.');
    }

    if (sale.status == SaleStatus.completed && sale.paidAmount < sale.grandTotal) {
      errors.add('Completed sale cannot have unpaid balances (Underpaid).');
    }

    if (errors.isNotEmpty) {
      throw SaleValidationException(
        'Sale validation failed.',
        details: errors,
      );
    }
  }
}