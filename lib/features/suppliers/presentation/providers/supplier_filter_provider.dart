// lib/features/suppliers/presentation/providers/supplier_filter_provider.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/supplier_status.dart';
import '../../domain/repositories/supplier_repository.dart';

/// Immutable state holding all active filters for the Supplier List.
class SupplierFilterState extends Equatable {
  final String? supplierType;
  final List<SupplierStatus>? statuses;
  final SupplierSortField sortBy;
  final SupplierSortOrder sortOrder;

  const SupplierFilterState({
    this.supplierType,
    this.statuses,
    this.sortBy = SupplierSortField.dateCreated,
    this.sortOrder = SupplierSortOrder.descending,
  });

  SupplierFilterState copyWith({
    String? supplierType,
    List<SupplierStatus>? statuses,
    SupplierSortField? sortBy,
    SupplierSortOrder? sortOrder,
  }) {
    return SupplierFilterState(
      supplierType: supplierType ?? this.supplierType,
      statuses: statuses ?? this.statuses,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [supplierType, statuses, sortBy, sortOrder];
}

/// Global provider for managing supplier filters and sorting preferences.
final supplierFilterProvider = NotifierProvider<SupplierFilterNotifier, SupplierFilterState>(() {
  return SupplierFilterNotifier();
});

class SupplierFilterNotifier extends Notifier<SupplierFilterState> {
  @override
  SupplierFilterState build() => const SupplierFilterState();

  void setSupplierType(String? type) {
    state = state.copyWith(supplierType: type);
  }

  void setStatuses(List<SupplierStatus>? statuses) {
    state = state.copyWith(statuses: statuses);
  }

  void setSort(SupplierSortField sortBy, SupplierSortOrder sortOrder) {
    state = state.copyWith(sortBy: sortBy, sortOrder: sortOrder);
  }

  void resetFilters() {
    state = const SupplierFilterState();
  }
}