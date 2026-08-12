// lib/features/suppliers/domain/engines/supplier_filter_engine.dart

import '../models/supplier_model.dart';
import '../models/supplier_status.dart';

/// Enterprise Filter Engine for complex procurement query combinations.
class SupplierFilterEngine {
  const SupplierFilterEngine._();

  /// Applies strict categorical and performance filters to a supplier list.
  static List<SupplierModel> applyFilters({
    required List<SupplierModel> source,
    String? supplierType,
    String? country,
    double? minRating,
    List<SupplierStatus>? statuses,
  }) {
    return source.where((supplier) {
      bool matches = true;

      // Filter by Supplier Type
      if (supplierType != null && supplierType.isNotEmpty) {
        if (supplier.supplierType != supplierType) matches = false;
      }

      // Filter by Country (International / Local Sourcing)
      if (country != null && country.isNotEmpty) {
        if (supplier.addressInfo.country.toLowerCase() != country.toLowerCase()) {
          matches = false;
        }
      }

      // Filter by Minimum Supplier Rating
      if (minRating != null) {
        if (supplier.rating < minRating) matches = false;
      }

      // Filter by Lifecycle Status
      if (statuses != null && statuses.isNotEmpty) {
        if (!statuses.contains(supplier.status)) matches = false;
      }

      return matches;
    }).toList();
  }
}