// lib/features/suppliers/domain/engines/supplier_sort_engine.dart

import '../models/supplier_model.dart';
import '../repositories/supplier_repository.dart';

/// Enterprise Sort Engine for Suppliers.
class SupplierSortEngine {
  const SupplierSortEngine._();

  /// Sorts a list of suppliers immutably.
  static List<SupplierModel> sort({
    required List<SupplierModel> source,
    required SupplierSortField sortBy,
    required SupplierSortOrder sortOrder,
  }) {
    final List<SupplierModel> mutableList = List<SupplierModel>.from(source);

    mutableList.sort((a, b) {
      int comparison = 0;

      switch (sortBy) {
        case SupplierSortField.name:
          comparison = a.supplierName.compareTo(b.supplierName);
          break;
        case SupplierSortField.companyName:
          comparison = a.companyName.compareTo(b.companyName);
          break;
        case SupplierSortField.dateCreated:
          comparison = a.createdDate.compareTo(b.createdDate);
          break;
        case SupplierSortField.creditLimit:
          comparison = a.creditLimit.compareTo(b.creditLimit);
          break;
        case SupplierSortField.rating:
          comparison = a.rating.compareTo(b.rating);
          break;
      }

      return sortOrder == SupplierSortOrder.ascending ? comparison : -comparison;
    });

    return mutableList;
  }
}