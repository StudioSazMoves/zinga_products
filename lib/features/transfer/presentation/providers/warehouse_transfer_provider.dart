// lib/features/transfer/presentation/providers/warehouse_transfer_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zinga_products/features/transfer/data/services/warehouse_transfer_service.dart';
import 'package:zinga_products/features/transfer/domain/repositories/warehouse_transfer_repository.dart';
import 'package:zinga_products/features/transfer/data/repositories/warehouse_transfer_repository_impl.dart';

final warehouseTransferServiceProvider = Provider<WarehouseTransferService>((ref) {
  return WarehouseTransferService();
});

final warehouseTransferRepositoryProvider = Provider<WarehouseTransferRepository>((ref) {
  return WarehouseTransferRepositoryImpl(service: ref.watch(warehouseTransferServiceProvider));
});

final warehouseTransferStreamProvider = StreamProvider<List<Map<String, dynamic>>>((ref) {
  final repository = ref.watch(warehouseTransferRepositoryProvider);
  return repository.streamTransfers();
});