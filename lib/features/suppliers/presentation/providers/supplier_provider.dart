// lib/features/suppliers/presentation/providers/supplier_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/supplier_model.dart';
import '../../domain/repositories/supplier_repository.dart';
import '../../data/repositories/supplier_repository_impl.dart';
import 'supplier_list_provider.dart';

/// Dependency Injection for the Supplier Repository.
final supplierRepositoryProvider = Provider<SupplierRepository>((ref) {
  return SupplierRepositoryImpl();
});

/// Handles Single Supplier Operations (Create, Update, Delete, Archive, Duplicate).
final supplierProvider = AsyncNotifierProvider<SupplierNotifier, void>(SupplierNotifier.new);

class SupplierNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Initial state is void; used solely for exposing loading/error states during mutations.
  }

  Future<void> createSupplier(SupplierModel supplier) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(supplierRepositoryProvider);
      await repo.createSupplier(supplier);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(supplierListProvider); // Auto-refresh list
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> updateSupplier(SupplierModel supplier) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(supplierRepositoryProvider);
      await repo.updateSupplier(supplier);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(supplierListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> deleteSupplier(String supplierId, String deletedBy) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(supplierRepositoryProvider);
      await repo.deleteSupplier(supplierId, deletedBy);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(supplierListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> archiveSupplier(String supplierId, String archivedBy) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(supplierRepositoryProvider);
      await repo.archiveSupplier(supplierId, archivedBy);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(supplierListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> duplicateSupplier(String supplierId, String newSupplierCode, String createdBy) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(supplierRepositoryProvider);
      await repo.duplicateSupplier(supplierId, newSupplierCode, createdBy);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(supplierListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }
}