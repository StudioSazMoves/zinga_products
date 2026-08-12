import '../models/stock_item_model.dart';
import '../models/stock_transaction_model.dart';
import '../models/stock_transfer_model.dart';
import 'stock_exception.dart';

/// Enterprise Validator for Stock Operations.
class StockValidator {
  StockValidator._(); // Prevent instantiation

  static void validateStockItem(StockItemModel item) {
    List<String> errors = [];

    if (item.quantityAvailable < 0) errors.add('Available quantity cannot be negative.');
    if (item.quantityReserved < 0) errors.add('Reserved quantity cannot be negative.');
    if (item.quantityDamaged < 0) errors.add('Damaged quantity cannot be negative.');
    if (item.minStockLevel < 0 || item.maxStockLevel < 0) {
      errors.add('Stock thresholds cannot be negative.');
    }
    if (item.maxStockLevel > 0 && item.minStockLevel > item.maxStockLevel) {
      errors.add('Minimum stock level cannot exceed maximum stock level.');
    }

    if (errors.isNotEmpty) {
      throw StockValidationException('Stock Item validation failed.', errors);
    }
  }

  static void validateTransaction(StockTransactionModel transaction) {
    if (transaction.quantity <= 0) {
      throw const StockValidationException(
        'Transaction validation failed.',
        ['Transaction quantity must be greater than zero.'],
      );
    }
  }

  static void validateTransfer(StockTransferModel transfer) {
    List<String> errors = [];

    if (transfer.quantity <= 0) {
      errors.add('Transfer quantity must be greater than zero.');
    }
    if (transfer.fromWarehouseId == transfer.toWarehouseId) {
      errors.add('Cannot transfer stock to the same warehouse.');
    }

    if (errors.isNotEmpty) {
      throw StockValidationException('Stock Transfer validation failed.', errors);
    }
  }
}