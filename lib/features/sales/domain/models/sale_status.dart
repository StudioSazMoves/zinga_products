// lib/features/sales/domain/models/sale_status.dart

/// Represents the enterprise transaction lifecycle status of a Sale.
enum SaleStatus {
  draft,
  pending,
  completed,
  refunded,
  cancelled;

  String toJson() => name;

  static SaleStatus fromJson(String json) {
    return SaleStatus.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => SaleStatus.draft,
    );
  }
}