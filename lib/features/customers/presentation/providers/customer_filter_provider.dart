// lib/features/customers/presentation/providers/customer_filter_provider.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/customer_status.dart';
import '../../domain/repositories/customer_repository.dart';

/// Immutable state holding all active filters for the Customer List.
class CustomerFilterState extends Equatable {
  final String? customerType;
  final String? customerGroup;
  final List<CustomerStatus>? statuses;
  final CustomerSortField sortBy;
  final CustomerSortOrder sortOrder;

  const CustomerFilterState({
    this.customerType,
    this.customerGroup,
    this.statuses,
    this.sortBy = CustomerSortField.dateCreated,
    this.sortOrder = CustomerSortOrder.descending,
  });

  CustomerFilterState copyWith({
    String? customerType,
    String? customerGroup,
    List<CustomerStatus>? statuses,
    CustomerSortField? sortBy,
    CustomerSortOrder? sortOrder,
  }) {
    return CustomerFilterState(
      customerType: customerType ?? this.customerType,
      customerGroup: customerGroup ?? this.customerGroup,
      statuses: statuses ?? this.statuses,
      sortBy: sortBy ?? this.sortBy,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  @override
  List<Object?> get props => [customerType, customerGroup, statuses, sortBy, sortOrder];
}

/// Global provider for managing customer filters and sorting preferences.
final customerFilterProvider = NotifierProvider<CustomerFilterNotifier, CustomerFilterState>(() {
  return CustomerFilterNotifier();
});

class CustomerFilterNotifier extends Notifier<CustomerFilterState> {
  @override
  CustomerFilterState build() => const CustomerFilterState();

  void setCustomerType(String? type) {
    state = state.copyWith(customerType: type);
  }

  void setCustomerGroup(String? group) {
    state = state.copyWith(customerGroup: group);
  }

  void setStatuses(List<CustomerStatus>? statuses) {
    state = state.copyWith(statuses: statuses);
  }

  void setSort(CustomerSortField sortBy, CustomerSortOrder sortOrder) {
    state = state.copyWith(sortBy: sortBy, sortOrder: sortOrder);
  }

  void resetFilters() {
    state = const CustomerFilterState();
  }
}