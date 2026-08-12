// lib/features/transfer/data/services/inventory_transfer_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zinga_products/features/transfer/domain/models/stock_movement_model.dart';
import 'package:zinga_products/features/transfer/data/services/stock_movement_service.dart';
import 'package:zinga_products/features/transfer/data/services/warehouse_transfer_history_service.dart';
import 'package:zinga_products/features/transfer/data/services/stock_audit_service.dart';

class InventoryTransferService {
  final FirebaseFirestore _firestore;
  final StockMovementService _movementService;
  final WarehouseTransferHistoryService _historyService;
  final StockAuditService _auditService;

  InventoryTransferService({
    FirebaseFirestore? firestore,
    StockMovementService? movementService,
    WarehouseTransferHistoryService? historyService,
    StockAuditService? auditService,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _movementService = movementService ?? StockMovementService(),
        _historyService = historyService ?? WarehouseTransferHistoryService(),
        _auditService = auditService ?? StockAuditService();

  Future<void> approveAndExecuteTransfer({
    required String transferId,
    required String userId,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final transferRef = _firestore.collection('warehouse_transfers').doc(transferId);
      final transferSnapshot = await transaction.get(transferRef);

      if (!transferSnapshot.exists) {
        throw Exception('Warehouse transfer record not found.');
      }

      final transferData = transferSnapshot.data()!;
      final status = transferData['status']?.toString() ?? 'Pending';

      if (status == 'Approved' || status == 'Completed') {
        throw Exception('Preventing duplicate execution: Transfer is already $status.');
      }

      final String transferNumber = transferData['id'] ?? transferId;
      final String sourceWarehouse = transferData['from'] ?? '';
      final String destinationWarehouse = transferData['to'] ?? '';
      final List<dynamic> items = transferData['items'] ?? [];

      for (var item in items) {
        final String productId = item['product'] ?? '';
        final String batchNumber = item['batch'] ?? '';
        final String expiryDate = item['expiry'] ?? '';
        final double transferQty = (item['transferQty'] as num?)?.toDouble() ?? 0.0;

        if (transferQty <= 0) {
          throw Exception('Invalid transfer quantity for product: $productId');
        }

        // 1. Source Inventory Query & Validation
        final sourceInventoryQuery = await _firestore
            .collection('inventory_stocks')
            .where('warehouse', isEqualTo: sourceWarehouse)
            .where('productId', isEqualTo: productId)
            .where('batchNumber', isEqualTo: batchNumber)
            .limit(1)
            .get();

        if (sourceInventoryQuery.docs.isEmpty) {
          throw Exception('Source stock batch not found for product $productId in warehouse $sourceWarehouse.');
        }

        final sourceDoc = sourceInventoryQuery.docs.first;
        final double currentSourceQty = (sourceDoc.data()['quantity'] as num?)?.toDouble() ?? 0.0;

        // 8. Prevent Negative Stock
        if (currentSourceQty < transferQty) {
          throw Exception('Insufficient stock in source warehouse ($sourceWarehouse). Available: $currentSourceQty, Required: $transferQty');
        }

        final double updatedSourceQty = currentSourceQty - transferQty;

        // Execute Deduct Stock
        transaction.update(sourceDoc.reference, {'quantity': updatedSourceQty});

        // 2. Destination Inventory Processing (Preserving Batch & Expiry)
        final destInventoryQuery = await _firestore
            .collection('inventory_stocks')
            .where('warehouse', isEqualTo: destinationWarehouse)
            .where('productId', isEqualTo: productId)
            .where('batchNumber', isEqualTo: batchNumber)
            .limit(1)
            .get();

        if (destInventoryQuery.docs.isNotEmpty) {
          final destDoc = destInventoryQuery.docs.first;
          final double currentDestQty = (destDoc.data()['quantity'] as num?)?.toDouble() ?? 0.0;
          final double updatedDestQty = currentDestQty + transferQty;
          transaction.update(destDoc.reference, {'quantity': updatedDestQty});
        } else {
          final newDestStockRef = _firestore.collection('inventory_stocks').doc();
          transaction.set(newDestStockRef, {
            'warehouse': destinationWarehouse,
            'productId': productId,
            'batchNumber': batchNumber,
            'expiryDate': expiryDate,
            'quantity': transferQty,
          });
        }

        // 6. Create Stock Movement History
        final movement = StockMovementModel(
          id: '',
          transferNumber: transferNumber,
          productId: productId,
          batchNumber: batchNumber,
          expiryDate: expiryDate,
          quantity: transferQty,
          sourceWarehouse: sourceWarehouse,
          destinationWarehouse: destinationWarehouse,
          movementType: 'WAREHOUSE_TRANSFER',
          status: 'Completed',
          userId: userId,
          timestamp: DateTime.now().toIso8601String(),
        );
        await _movementService.recordMovement(movement, transaction);

        // Transfer History Entry
        await _historyService.logTransferHistory({
          'transferNumber': transferNumber,
          'date': DateTime.now().toIso8601String().substring(0, 10),
          'user': userId,
          'product': productId,
          'batch': batchNumber,
          'expiry': expiryDate,
          'quantity': transferQty,
          'sourceWarehouse': sourceWarehouse,
          'destinationWarehouse': destinationWarehouse,
          'status': 'Completed',
          'timestamp': DateTime.now().toIso8601String(),
        }, transaction);
      }

      // Update Transfer Status to Completed
      transaction.update(transferRef, {'status': 'Completed'});

      // 7. Create Audit Log
      await _auditService.logAudit(
        action: 'Approved',
        entityId: transferNumber,
        userId: userId,
        details: {'transferId': transferId, 'source': sourceWarehouse, 'destination': destinationWarehouse},
        transaction: transaction,
      );
    });
  }
}