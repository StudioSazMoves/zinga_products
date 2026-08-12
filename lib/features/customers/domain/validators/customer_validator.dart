// lib/features/customers/domain/validators/customer_validator.dart

import '../models/customer_model.dart';
import '../exceptions/customer_exception.dart';

/// Enterprise Business Logic Validator for ZINGA PRODUCTS Customers.
class CustomerValidator {
  const CustomerValidator._();

  /// Validates a customer before creation or update.
  /// Throws [CustomerValidationException] if rules are violated.
  static void validate(CustomerModel customer) {
    final List<String> errors = [];

    if (customer.customerId.trim().isEmpty) {
      errors.add('Customer ID cannot be empty.');
    }

    if (customer.customerCode.trim().isEmpty) {
      errors.add('Customer Code is required for tracking.');
    }

    if (customer.fullName.trim().isEmpty) {
      errors.add('Customer Full Name is required.');
    }

    // Phone Validation (Basic length check for Sri Lankan / Intl standards)
    if (customer.contactInfo.primaryPhone.trim().isEmpty) {
      errors.add('Primary Phone Number is required.');
    } else if (customer.contactInfo.primaryPhone.length < 9) {
      errors.add('Primary Phone Number is invalid.');
    }

    // Email Validation (If provided)
    if (customer.contactInfo.email.isNotEmpty) {
      final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
      if (!emailRegex.hasMatch(customer.contactInfo.email)) {
        errors.add('Email address format is invalid.');
      }
    }

    // Credit Limit Validation
    if (customer.creditLimit < 0) {
      errors.add('Credit Limit cannot be negative.');
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Customer validation failed.',
        details: errors,
      );
    }
  }
}