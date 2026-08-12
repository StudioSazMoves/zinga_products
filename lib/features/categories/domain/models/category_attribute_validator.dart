// lib/features/categories/domain/models/category_attribute_validator.dart

import 'category_attribute_model.dart';
import 'attribute_type.dart';

/// Enterprise Validation Engine for Dynamic Category Attributes.
class CategoryAttributeValidator {
  const CategoryAttributeValidator._();

  /// Validates a given value against attribute configuration rules.
  static String? validate({
    required CategoryAttributeModel attribute,
    required dynamic value,
  }) {
    // 1. Check Required Constraint
    if (attribute.isRequired) {
      if (value == null || (value is String && value.trim().isEmpty) || (value is List && value.isEmpty)) {
        return 'Attribute "${attribute.attributeNameEnglish}" is required.';
      }
    } else {
      if (value == null || (value is String && value.trim().isEmpty)) {
        return null; // Optional and empty is valid
      }
    }

    // 2. Type-Specific Validation
    switch (attribute.attributeType) {
      case AttributeType.text:
        if (value is! String) return 'Must be a valid text string.';
        if (attribute.maxLength != null && value.length > attribute.maxLength!) {
          return 'Maximum length allowed is ${attribute.maxLength} characters.';
        }
        if (attribute.regexPattern != null && attribute.regexPattern!.isNotEmpty) {
          final regExp = RegExp(attribute.regexPattern!);
          if (!regExp.hasMatch(value)) {
            return 'Invalid format for ${attribute.attributeNameEnglish}.';
          }
        }
        break;

      case AttributeType.number:
        final numVal = num.tryParse(value.toString());
        if (numVal == null) return 'Must be a valid integer number.';
        if (attribute.minValue != null && numVal < attribute.minValue!) {
          return 'Minimum allowed value is ${attribute.minValue}.';
        }
        if (attribute.maxValue != null && numVal > attribute.maxValue!) {
          return 'Maximum allowed value is ${attribute.maxValue}.';
        }
        break;

      case AttributeType.decimal:
        final decVal = double.tryParse(value.toString());
        if (decVal == null) return 'Must be a valid decimal number.';
        if (attribute.minValue != null && decVal < attribute.minValue!) {
          return 'Minimum allowed value is ${attribute.minValue}.';
        }
        if (attribute.maxValue != null && decVal > attribute.maxValue!) {
          return 'Maximum allowed value is ${attribute.maxValue}.';
        }
        break;

      case AttributeType.boolean:
        if (value is! bool) {
          final str = value.toString().toLowerCase();
          if (str != 'true' && str != 'false' && str != '1' && str != '0') {
            return 'Must be a boolean value (true/false).';
          }
        }
        break;

      case AttributeType.dropdown:
        final validValues = attribute.options.map((o) => o.value).toList();
        if (!validValues.contains(value.toString())) {
          return 'Selected option is invalid for ${attribute.attributeNameEnglish}.';
        }
        break;

      case AttributeType.multiSelect:
        if (value is! List) return 'Must be a list of selected options.';
        final validValues = attribute.options.map((o) => o.value).toSet();
        for (final item in value) {
          if (!validValues.contains(item.toString())) {
            return 'One or more selected options are invalid.';
          }
        }
        break;

      case AttributeType.colorPicker:
        if (value is! String || !value.startsWith('#') || (value.length != 7 && value.length != 9)) {
          return 'Must be a valid Hex color code (e.g., #FF0000).';
        }
        break;

      case AttributeType.date:
        if (value is DateTime) break;
        if (value is String) {
          if (DateTime.tryParse(value) == null) {
            return 'Must be a valid date format.';
          }
        } else {
          return 'Must be a valid date.';
        }
        break;

      case AttributeType.image:
      case AttributeType.file:
        if (value is! String || value.trim().isEmpty) {
          return 'Must provide a valid storage URL or path.';
        }
        break;
    }

    return null; // Validation passed successfully
  }
}