// lib/features/suppliers/data/services/supplier_index_service.dart

import '../../domain/models/supplier_model.dart';

/// In-Memory Index Service for lightning-fast lookups and search indexing.
class SupplierIndexService {
  final Map<String, SupplierModel> _codeIndex = {};
  final Map<String, List<SupplierModel>> _typeIndex = {};

  /// Builds indices from a fresh list of suppliers.
  void buildIndices(List<SupplierModel> suppliers) {
    _codeIndex.clear();
    _typeIndex.clear();

    for (final supplier in suppliers) {
      // Index by Supplier Code
      _codeIndex[supplier.supplierCode.toLowerCase()] = supplier;

      // Index by Supplier Type
      _typeIndex.putIfAbsent(supplier.supplierType, () => []).add(supplier);
    }
  }

  /// Fast O(1) lookup by Supplier Code.
  SupplierModel? findByCode(String code) {
    return _codeIndex[code.toLowerCase()];
  }

  /// Fast lookup by Supplier Type category.
  List<SupplierModel> findByType(String type) {
    return _typeIndex[type] ?? [];
  }

  void clear() {
    _codeIndex.clear();
    _typeIndex.clear();
  }
}