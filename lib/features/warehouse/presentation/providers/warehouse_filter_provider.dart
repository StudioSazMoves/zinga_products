import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/warehouse_status_model.dart';
import '../../domain/models/warehouse_type_model.dart';

/// Immutable State model for Enterprise Warehouse Filtering and Sorting.
class WarehouseFilterState extends Equatable {
  final WarehouseType? type;
  final WarehouseStatus? status;
  final String sortBy;
  final bool ascending;

  const WarehouseFilterState({
    this.type,
    this.status,
    this.sortBy = 'createdDate',
    this.ascending = false,
  });

  WarehouseFilterState copyWith({
    WarehouseType? type,
    WarehouseStatus? status,
    String? sortBy,
    bool? ascending,
    bool clearType = false,
    bool clearStatus = false,
  }) {
    return WarehouseFilterState(
      type: clearType ? null : (type ?? this.type),
      status: clearStatus ? null : (status ?? this.status),
      sortBy: sortBy ?? this.sortBy,
      ascending: ascending ?? this.ascending,
    );
  }

  @override
  List<Object?> get props => [type, status, sortBy, ascending];
}

/// Manages the complex filtering and sorting state synchronously.
class WarehouseFilterNotifier extends Notifier<WarehouseFilterState> {
  @override
  WarehouseFilterState build() {
    return const WarehouseFilterState(); // Default filters
  }

  void updateType(WarehouseType? type) {
    state = state.copyWith(type: type, clearType: type == null);
  }

  void updateStatus(WarehouseStatus? status) {
    state = state.copyWith(status: status, clearStatus: status == null);
  }

  void updateSorting({required String sortBy, required bool ascending}) {
    state = state.copyWith(sortBy: sortBy, ascending: ascending);
  }

  void clearAllFilters() {
    state = const WarehouseFilterState();
  }
}

final warehouseFilterProvider = NotifierProvider<WarehouseFilterNotifier, WarehouseFilterState>(
  WarehouseFilterNotifier.new,
);