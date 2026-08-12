// lib/features/transfer/data/repositories/warehouse_transfer_repository_impl.dart

import 'package:zinga_products/features/transfer/domain/repositories/warehouse_transfer_repository.dart';
import 'package:zinga_products/features/transfer/data/services/warehouse_transfer_service.dart';

class WarehouseTransferRepositoryImpl implements WarehouseTransferRepository {
  final WarehouseTransferService _service;

  WarehouseTransferRepositoryImpl({required this._service});

  @override
  Stream<List<Map<String, dynamic>>> streamTransfers() {
    return _service.streamTransfers();
  }

  @override
  Future<void> createTransfer(Map<String, dynamic> transferData) async {
    try {
      await _service.createTransfer(transferData);
    } catch (e) {
      throw Exception('Failed to create transfer: $e');
    }
  }

  @override
  Future<void> updateTransfer(String id, Map<String, dynamic> transferData) async {
    try {
      await _service.updateTransfer(id, transferData);
    } catch (e) {
      throw Exception('Failed to update transfer: $e');
    }
  }

  @override
  Future<void> deleteTransfer(String id) async {
    try {
      await _service.deleteTransfer(id);
    } catch (e) {
      throw Exception('Failed to delete transfer: $e');
    }
  }
}