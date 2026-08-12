// lib/features/production/domain/repositories/production_repository.dart

import '../models/production_order_model.dart';
import '../models/production_status.dart';

/// Abstract Enterprise Repository contract for Production Order Management.
abstract class ProductionRepository {
  Future<void> createProductionOrder(ProductionOrderModel order);

  Future<void> updateProductionOrder(ProductionOrderModel order);

  Future<ProductionOrderModel?> getProductionOrderById(String orderId);

  Stream<List<ProductionOrderModel>> getProductionOrdersStream({ProductionStatus? status});

  Future<void> updateOrderStatus({
    required String orderId,
    required ProductionStatus newStatus,
    required String updatedBy,
  });

  Future<void> generateFinishedGoods({
    required String orderId,
    required double actualProducedQuantity,
    required String processedBy,
  });
}