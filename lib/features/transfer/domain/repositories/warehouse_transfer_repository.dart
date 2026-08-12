// lib/features/transfer/domain/repositories/warehouse_transfer_repository.dart

abstract class WarehouseTransferRepository {
  Stream<List<Map<String, dynamic>>> streamTransfers();
  Future<void> createTransfer(Map<String, dynamic> transferData);
  Future<void> updateTransfer(String id, Map<String, dynamic> transferData);
  Future<void> deleteTransfer(String id);
}