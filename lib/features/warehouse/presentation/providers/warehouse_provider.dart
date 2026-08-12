import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/repositories/warehouse_repository.dart';
import '../../domain/repositories/warehouse_repository_impl.dart';

/// Exposes the core Enterprise Warehouse Repository.
/// This allows us to easily mock the repository during testing.
final warehouseRepositoryProvider = Provider<WarehouseRepository>((ref) {
  // In a fully integrated app, you might inject Firestore and Local Storage here.
  return WarehouseRepositoryImpl();
});