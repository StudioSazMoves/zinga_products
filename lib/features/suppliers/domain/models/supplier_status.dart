// lib/features/suppliers/domain/models/supplier_status.dart

/// Represents the lifecycle status of an enterprise supplier.
enum SupplierStatus {
  active,
  inactive,
  suspended,
  archived,
  blacklisted;

  /// Converts the enum to a JSON string.
  String toJson() => name;

  /// Parses the enum from a JSON string.
  static SupplierStatus fromJson(String json) {
    return SupplierStatus.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => SupplierStatus.active,
    );
  }
}