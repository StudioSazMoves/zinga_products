// lib/features/customers/domain/engines/customer_filter_engine.dart

import '../models/customer_model.dart';
import '../models/customer_status.dart';

/// Enterprise Filter Engine for complex CRM query combinations.
class CustomerFilterEngine {
  const CustomerFilterEngine._();

  /// Applies multiple strict categorical filters to a customer list.
  static List<CustomerModel> applyFilters({
    required List<CustomerModel> source,
    String? customerType,
    String? customerGroup,
    List<CustomerStatus>? statuses,
  }) {
    return source.where((customer) {
      bool matches = true;

      // Filter by Customer Type (Retail, Wholesale, Export, etc.)
      if (customerType != null && customerType.isNotEmpty) {
        if (customer.customerType != customerType) matches = false;
      }

      // Filter by VIP / Loyalty Groups
      if (customerGroup != null && customerGroup.isNotEmpty) {
        if (customer.customerGroup != customerGroup) matches = false;
      }

      // Filter by Lifecycle Status (Active, Suspended, etc.)
      if (statuses != null && statuses.isNotEmpty) {
        if (!statuses.contains(customer.status)) matches = false;
      }

      return matches;
    }).toList();
  }
}