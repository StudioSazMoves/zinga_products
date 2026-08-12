// lib/features/purchase_orders/domain/models/purchase_order_status.dart

/// Represents the lifecycle status of an Enterprise Purchase Order.
enum PurchaseOrderStatus {
  draft,
  pendingApproval,
  approved,
  ordered,
  received,
  partialReceived,
  completed,
  cancelled;

  String toJson() => name;

  static PurchaseOrderStatus fromJson(String json) {
    return PurchaseOrderStatus.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => PurchaseOrderStatus.draft,
    );
  }
}