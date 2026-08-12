// lib/features/customers/domain/engines/customer_sort_engine.dart

import '../models/customer_model.dart';
import '../repositories/customer_repository.dart';

/// Enterprise Sort Engine.
/// Handles ascending and descending sorting based on dynamic fields.
class CustomerSortEngine {
  const CustomerSortEngine._();

  /// Sorts a list of customers immutably.
  static List<CustomerModel> sort({
    required List<CustomerModel> source,
    required CustomerSortField sortBy,
    required CustomerSortOrder sortOrder,
  }) {
    // Create a mutable copy to avoid modifying the original state
    final List<CustomerModel> mutableList = List<CustomerModel>.from(source);

    mutableList.sort((a, b) {
      int comparison = 0;

      switch (sortBy) {
        case CustomerSortField.name:
          comparison = a.fullName.compareTo(b.fullName);
          break;
        case CustomerSortField.dateCreated:
          comparison = a.createdDate.compareTo(b.createdDate);
          break;
        case CustomerSortField.creditLimit:
          comparison = a.creditLimit.compareTo(b.creditLimit);
          break;
        case CustomerSortField.loyaltyPoints:
          comparison = a.loyaltyPoints.compareTo(b.loyaltyPoints);
          break;
      }

      return sortOrder == CustomerSortOrder.ascending ? comparison : -comparison;
    });

    return mutableList;
  }
}