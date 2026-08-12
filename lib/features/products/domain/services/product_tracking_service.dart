// lib/features/products/domain/services/product_tracking_service.dart

import '../models/tracking/batch_model.dart';

enum DispatchStrategy { fifo, fefo }

/// Abstract contract for Enterprise Traceability and Inventory Routing.
abstract class ProductTrackingService {

  /// Registers a newly manufactured batch (Defaults to Quarantine status).
  Future<BatchModel> registerNewBatch(BatchModel batch);

  /// Approves a batch after QC testing (Changes status to Released).
  Future<void> releaseBatchForSale(String batchId);

  /// Recalls a batch globally in case of product issues.
  Future<void> recallBatch(String batchId, String reason);

  /// Deducts quantity from a specific batch upon sale/dispatch.
  Future<void> deductBatchQuantity(String batchId, int quantity);

  /// Gets all active batches for a specific product variant.
  Future<List<BatchModel>> getActiveBatches(String variantId);

  /// CORE ERP LOGIC: Determines exactly which batch should be picked from the warehouse next.
  /// Strategy [fifo]: First In, First Out (Based on Manufacturing Date).
  /// Strategy [fefo]: First Expired, First Out (Crucial for Natural/Herbal Products).
  Future<BatchModel?> getNextBatchForDispatch({
    required String variantId,
    required DispatchStrategy strategy,
  });

  /// Traceability: Retrieves the entire lifecycle of a specific batch number.
  Future<Map<String, dynamic>> traceBatchHistory(String batchNumber);
}