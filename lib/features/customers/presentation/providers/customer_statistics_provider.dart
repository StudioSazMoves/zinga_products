// lib/features/customers/presentation/providers/customer_statistics_provider.dart

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/customer_status.dart';
import '../../domain/models/customer_constants.dart';
import 'customer_list_provider.dart';

/// Immutable model holding CRM dashboard metrics.
class CustomerStatistics extends Equatable {
  final int totalCustomers;
  final int activeCustomers;
  final int pendingCustomers;
  final int suspendedCustomers;
  final int vipCustomers;

  const CustomerStatistics({
    required this.totalCustomers,
    required this.activeCustomers,
    required this.pendingCustomers,
    required this.suspendedCustomers,
    required this.vipCustomers,
  });

  @override
  List<Object?> get props => [
    totalCustomers,
    activeCustomers,
    pendingCustomers,
    suspendedCustomers,
    vipCustomers,
  ];
}

/// Automatically computes dashboard statistics based on the current loaded customer list.
final customerStatisticsProvider = Provider<CustomerStatistics>((ref) {
  final customerListState = ref.watch(customerListProvider);

  // Fallback to zeros if loading or error
  final customers = customerListState.value ?? [];

  int active = 0;
  int pending = 0;
  int suspended = 0;
  int vip = 0;

  for (final customer in customers) {
    if (customer.status == CustomerStatus.active) active++;
    if (customer.status == CustomerStatus.pending) pending++;
    if (customer.status == CustomerStatus.suspended) suspended++;

    if (customer.customerGroup == CustomerConstants.groupVIP) vip++;
  }

  return CustomerStatistics(
    totalCustomers: customers.length,
    activeCustomers: active,
    pendingCustomers: pending,
    suspendedCustomers: suspended,
    vipCustomers: vip,
  );
});