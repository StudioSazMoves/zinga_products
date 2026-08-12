// lib/features/suppliers/domain/repositories/supplier_repository.dart

import '../models/supplier_model.dart';
import '../models/supplier_status.dart';

/// Defines the sort options available for supplier queries.
enum SupplierSortField { name, companyName, dateCreated, creditLimit, rating }

/// Defines the sort order to prevent naming conflicts with other modules.
enum SupplierSortOrder { ascending, descending }

/// Abstract contract for Enterprise Supplier Data Operations.
abstract class SupplierRepository {

  /// Creates a new supplier with audit trails.
  Future<SupplierModel> createSupplier(SupplierModel supplier);

  /// Updates an existing supplier.
  Future<SupplierModel> updateSupplier(SupplierModel supplier);

  /// Soft deletes a supplier (Changes status to inactive, keeps in DB).
  Future<void> deleteSupplier(String supplierId, String deletedBy);

  /// Archives a supplier who is no longer active.
  Future<void> archiveSupplier(String supplierId, String archivedBy);

  /// Restores an archived or soft-deleted supplier back to active.
  Future<void> restoreSupplier(String supplierId, String restoredBy);

  /// Duplicates an existing supplier profile for quick data entry.
  Future<SupplierModel> duplicateSupplier(String supplierId, String newSupplierCode, String createdBy);

  /// Retrieves a single supplier by ID.
  Future<SupplierModel?> getSupplierById(String supplierId);

  /// Advanced Search, Filter, Sort, and Pagination for Procurement Dashboards.
  Future<List<SupplierModel>> getSuppliers({
    String? searchQuery,
    String? supplierType,
    List<SupplierStatus>? statuses,
    SupplierSortField sortBy = SupplierSortField.dateCreated,
    SupplierSortOrder sortOrder = SupplierSortOrder.descending,
    int limit = 50,
    int offset = 0,
  });

  /// Synchronizes local offline changes with the cloud DB.
  Future<void> syncOfflineData();
}