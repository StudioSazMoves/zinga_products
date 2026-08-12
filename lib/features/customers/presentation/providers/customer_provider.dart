// lib/features/customers/presentation/providers/customer_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/customer_model.dart';
import 'customer_list_provider.dart'; // Gets both customerRepositoryProvider & customerListProvider

/// Handles Single Customer Operations.
final customerProvider = AsyncNotifierProvider<CustomerNotifier, void>(() {
  return CustomerNotifier();
});

class CustomerNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // Initial state is void
  }

  Future<void> createCustomer(CustomerModel customer) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(customerRepositoryProvider);
      await repo.createCustomer(customer);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(customerListProvider); // Auto-refresh list
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> updateCustomer(CustomerModel customer) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(customerRepositoryProvider);
      await repo.updateCustomer(customer);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(customerListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> deleteCustomer(String customerId, String deletedBy) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(customerRepositoryProvider);
      await repo.deleteCustomer(customerId, deletedBy);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(customerListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> archiveCustomer(String customerId, String archivedBy) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(customerRepositoryProvider);
      await repo.archiveCustomer(customerId, archivedBy);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(customerListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }

  Future<void> duplicateCustomer(String customerId, String newCustomerCode, String createdBy) async {
    state = const AsyncValue<void>.loading();
    try {
      final repo = ref.read(customerRepositoryProvider);
      await repo.duplicateCustomer(customerId, newCustomerCode, createdBy);
      state = const AsyncValue<void>.data(null);
      ref.invalidate(customerListProvider);
    } catch (e, stack) {
      state = AsyncValue<void>.error(e, stack);
    }
  }
}