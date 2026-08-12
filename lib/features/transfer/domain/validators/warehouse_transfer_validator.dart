// lib/features/transfer/domain/validators/warehouse_transfer_validator.dart

class WarehouseTransferValidator {
  static String? validateWarehouses(String? fromWarehouse, String? toWarehouse) {
    if (fromWarehouse == null || fromWarehouse.isEmpty) {
      return 'Source warehouse must exist.';
    }
    if (toWarehouse == null || toWarehouse.isEmpty) {
      return 'Destination warehouse must exist.';
    }
    if (fromWarehouse == toWarehouse) {
      return 'Cannot transfer to the same warehouse.';
    }
    return null;
  }

  static String? validateQuantity(double transferQty, double availableQty) {
    if (transferQty < 0) {
      return 'Negative quantity is not allowed.';
    }
    if (transferQty > availableQty) {
      return 'Transfer quantity cannot exceed available stock.';
    }
    return null;
  }

  static String? validateProduct(String? productId) {
    if (productId == null || productId.isEmpty) {
      return 'Product must exist.';
    }
    return null;
  }
}