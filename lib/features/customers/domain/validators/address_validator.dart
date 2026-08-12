// lib/features/customers/domain/validators/address_validator.dart

import '../models/delivery_address_model.dart';
import '../models/billing_address_model.dart';
import '../exceptions/customer_exception.dart';

/// Enterprise validator for customer billing and delivery addresses.
class AddressValidator {
  const AddressValidator._();

  /// Validates a delivery address before saving.
  /// Checks for valid GPS coordinates if provided.
  static void validateDeliveryAddress(DeliveryAddressModel address) {
    final List<String> errors = [];

    _validateCommonFields(
      addressLine1: address.addressLine1,
      city: address.city,
      country: address.country,
      errors: errors,
    );

    // GPS Coordinate Validation
    if (address.latitude != null || address.longitude != null) {
      if (address.latitude == null || address.longitude == null) {
        errors.add('Both latitude and longitude must be provided together.');
      } else {
        if (address.latitude! < -90 || address.latitude! > 90) {
          errors.add('Latitude must be between -90 and 90 degrees.');
        }
        if (address.longitude! < -180 || address.longitude! > 180) {
          errors.add('Longitude must be between -180 and 180 degrees.');
        }
      }
    }

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Delivery address validation failed.',
        details: errors,
      );
    }
  }

  /// Validates a billing address before saving.
  static void validateBillingAddress(BillingAddressModel address) {
    final List<String> errors = [];

    _validateCommonFields(
      addressLine1: address.addressLine1,
      city: address.city,
      country: address.country,
      errors: errors,
    );

    if (errors.isNotEmpty) {
      throw CustomerValidationException(
        'Billing address validation failed.',
        details: errors,
      );
    }
  }

  static void _validateCommonFields({
    required String addressLine1,
    required String city,
    required String country,
    required List<String> errors,
  }) {
    if (addressLine1.trim().isEmpty) {
      errors.add('Address Line 1 is required.');
    }
    if (city.trim().isEmpty) {
      errors.add('City is required.');
    }
    if (country.trim().isEmpty) {
      errors.add('Country is required.');
    }
  }
}