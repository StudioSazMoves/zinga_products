// lib/features/customers/domain/models/customer_status.dart

/// Represents the lifecycle status of an enterprise customer.
enum CustomerStatus {
  pending,
  active,
  inactive,
  suspended,
  blacklisted;

  /// Converts the enum to a JSON string.
  String toJson() => name;

  /// Parses the enum from a JSON string.
  static CustomerStatus fromJson(String json) {
    return CustomerStatus.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => CustomerStatus.pending,
    );
  }
}