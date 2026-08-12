// lib/features/suppliers/presentation/providers/supplier_statistics_provider.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/supplier_status.dart';
import 'supplier_list_provider.dart';

/// Immutable model holding Procurement dashboard metrics.
class SupplierStatistics extends Equatable {
  final int totalSuppliers;
  final int activeSuppliers;
  final int suspendedSuppliers;
  final int blacklistedSuppliers;

  const SupplierStatistics({
    required this.totalSuppliers,
    required this.activeSuppliers,
    required this.suspendedSuppliers,
    required this.blacklistedSuppliers,
  });

  @override
  List<Object?> get props => [
    totalSuppliers,
    activeSuppliers,
    suspendedSuppliers,
    blacklistedSuppliers,
  ];
}

/// Automatically computes dashboard statistics based on the loaded supplier list.
final supplierStatisticsProvider = Provider<SupplierStatistics>((ref) {
  final supplierListState = ref.watch(supplierListProvider);

  final suppliers = supplierListState.value ?? [];

  int active = 0;
  int suspended = 0;
  int blacklisted = 0;

  for (final supplier in suppliers) {
    if (supplier.status == SupplierStatus.active) active++;
    if (supplier.status == SupplierStatus.suspended) suspended++;
    if (supplier.status == SupplierStatus.blacklisted) blacklisted++;
  }

  return SupplierStatistics(
    totalSuppliers: suppliers.length,
    activeSuppliers: active,
    suspendedSuppliers: suspended,
    blacklistedSuppliers: blacklisted,
  );
});