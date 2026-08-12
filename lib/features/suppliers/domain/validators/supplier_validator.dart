// lib/features/suppliers/domain/validators/supplier_validator.dart

import '../models/supplier_model.dart';
import '../exceptions/supplier_exception.dart'; // මේ ලින්ක් එක දැන් හරියටම වැඩ කරනවා

/// Enterprise Business Logic Validator for ZINGA PRODUCTS Suppliers.
class SupplierValidator {
  const SupplierValidator._();

  /// Validates a supplier before creation or update.
  /// Throws [SupplierValidationException] if business rules are violated.
  static void validate(SupplierModel supplier) {
    final List<String> errors = [];

    if (supplier.supplierId.trim().isEmpty) {
      errors.add('Supplier ID cannot be empty.');
    }

    if (supplier.supplierCode.trim().isEmpty) {
      errors.add('Supplier Code is required for tracking and invoices.');
    }

    if (supplier.companyName.trim().isEmpty) {
      errors.add('Company Name is required.');
    }

    if (supplier.supplierName.trim().isEmpty) {
      errors.add('Supplier/Contact Name is required.');
    }

    // Contact Validation
    if (supplier.contactInfo.primaryPhone.trim().isEmpty) {
      errors.add('Primary Phone Number is required.');
    } else if (supplier.contactInfo.primaryPhone.length < 9) {
      errors.add('Primary Phone Number is invalid.');
    }

    if (supplier.contactInfo.email.isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(supplier.contactInfo.email)) {
        errors.add('Email address format is invalid.');
      }
    }

    // Financial Validation
    if (supplier.creditLimit < 0) {
      errors.add('Credit Limit cannot be negative.');
    }

    if (supplier.rating < 0.0 || supplier.rating > 5.0) {
      errors.add('Supplier rating must be between 0.0 and 5.0.');
    }

    if (errors.isNotEmpty) {
      throw SupplierValidationException(
        'Supplier validation failed.',
        details: errors,
      );
    }
  }
}