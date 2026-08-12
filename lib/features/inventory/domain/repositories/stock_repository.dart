import '../models/stock_adjustment_model.dart';
import '../models/stock_history_model.dart';
import '../models/stock_item_model.dart';
import '../models/stock_transaction_model.dart';
import '../models/stock_transfer_model.dart';

/// The core Enterprise Repository Interface for the Stock Module.
abstract class StockRepository {

  // ==========================================
  // CORE STOCK OPERATIONS
  // ==========================================

  /// Retrieves the current snapshot of a stock item.
  Future<StockItemModel?> getStockItem(String id);

  /// Retrieves items that have fallen below their minStockLevel.
  Future<List<StockItemModel>> getLowStockItems(String warehouseId);

  // ==========================================
  // TRANSACTIONS & MOVEMENTS
  // ==========================================

  /// Processes incoming stock from suppliers or production.
  Future<void> processStockIn(StockTransactionModel transaction);

  /// Processes outgoing stock to customers or fulfillment.
  Future<void> processStockOut(StockTransactionModel transaction);

  /// Initiates a transfer between two different warehouses.
  Future<void> transferStock(StockTransferModel transfer);

  /// Applies manual stock corrections (damages, additions, returns).
  Future<void> adjustStock(StockAdjustmentModel adjustment);

  // ==========================================
  // RESERVATION SYSTEM (E-Commerce Ready)
  // ==========================================

  /// Locks a specific quantity of stock for a pending order.
  Future<void> reserveStock({required String stockItemId, required double quantity, required String referenceId});

  /// Releases locked stock back to available pool if an order is cancelled.
  Future<void> releaseStock({required String stockItemId, required double quantity, required String referenceId});

  // ==========================================
  // AUDIT & HISTORY
  // ==========================================

  /// Retrieves the lifecycle and audit trail of a specific stock item.
  Future<List<StockHistoryModel>> getStockHistory(String stockItemId);
}