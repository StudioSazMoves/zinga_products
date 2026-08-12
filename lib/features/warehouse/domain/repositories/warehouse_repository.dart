import '../models/warehouse_model.dart';
import '../models/warehouse_status_model.dart';
import '../models/warehouse_type_model.dart';

/// The core Enterprise Repository Interface for Warehouse Module.
/// Defines the contract for all data operations independently of the actual database.
abstract class WarehouseRepository {

  // ==========================================
  // CORE CRUD OPERATIONS
  // ==========================================

  /// Creates a new warehouse.
  Future<WarehouseModel> createWarehouse(WarehouseModel warehouse);

  /// Updates an existing warehouse.
  Future<WarehouseModel> updateWarehouse(WarehouseModel warehouse);

  /// Retrieves a warehouse by its unique ID.
  Future<WarehouseModel?> getWarehouseById(String id);

  /// Soft deletes a warehouse (marks as deleted/inactive without wiping data).
  /// [deletedBy] ensures Audit Trail tracking.
  Future<void> deleteWarehouse(String id, {required String deletedBy});

  // ==========================================
  // STATUS MANAGEMENT
  // ==========================================

  /// Archives a warehouse for historical purposes.
  Future<void> archiveWarehouse(String id, {required String archivedBy});

  /// Restores an archived or soft-deleted warehouse.
  Future<void> restoreWarehouse(String id, {required String restoredBy});

  // ==========================================
  // QUERY & FILTERING
  // ==========================================

  /// Advanced search for warehouses based on a query string (name, code, city, etc.).
  Future<List<WarehouseModel>> searchWarehouses(String query);

  /// Filters warehouses by exact attributes.
  Future<List<WarehouseModel>> filterWarehouses({
    WarehouseType? type,
    WarehouseStatus? status,
    String? country,
    bool? isTemperatureControlled,
  });

  // ==========================================
  // ENTERPRISE PAGINATION & SORTING
  // ==========================================

  /// Retrieves a paginated list of warehouses.
  /// [lastDocumentId] is used for cursor-based pagination.
  Future<List<WarehouseModel>> getWarehousesPaginated({
    required int limit,
    String? lastDocumentId,
    String sortBy = 'createdDate',
    bool ascending = false,
  });

  // ==========================================
  // ANALYTICS & STATISTICS
  // ==========================================

  /// Retrieves statistical data regarding warehouses.
  /// Returns a map (e.g., {'total': 15, 'active': 10, 'maintenance': 2, 'archived': 3})
  Future<Map<String, int>> getWarehouseStatistics();
}