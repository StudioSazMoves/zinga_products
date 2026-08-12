// lib/features/customers/presentation/screens/customer_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/customer_model.dart';
import '../providers/customer_provider.dart';
import '../providers/customer_list_provider.dart';
import '../providers/customer_search_provider.dart';
import '../providers/customer_statistics_provider.dart';
import '../widgets/customer_table.dart';
import '../widgets/customer_card.dart';
import '../widgets/customer_form.dart';
import '../widgets/customer_details_dialog.dart';

class CustomerScreen extends ConsumerWidget {
  const CustomerScreen({super.key});

  void _showCustomerForm(BuildContext context, WidgetRef ref, [CustomerModel? customer]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: CustomerForm(
          initialCustomer: customer,
          onSubmit: (newCustomer) {
            Navigator.pop(context);
            if (customer == null) {
              ref.read(customerProvider.notifier).createCustomer(newCustomer);
            } else {
              ref.read(customerProvider.notifier).updateCustomer(newCustomer);
            }
          },
        ),
      ),
    );
  }

  void _showCustomerDetails(BuildContext context, CustomerModel customer) {
    showDialog(
      context: context,
      builder: (context) => CustomerDetailsDialog(customer: customer),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, CustomerModel customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Deletion'),
        content: Text('Are you sure you want to delete ${customer.fullName}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () {
              Navigator.pop(context);
              ref.read(customerProvider.notifier).deleteCustomer(customer.customerId, 'Admin');
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerListState = ref.watch(customerListProvider);
    final statistics = ref.watch(customerStatisticsProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        title: const Text('Customers Master', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Theme.of(context).colorScheme.surface,
        scrolledUnderElevation: 0,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: FilledButton.icon(
              onPressed: () => _showCustomerForm(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('New Customer'),
            ),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Statistics & Search Bar Row
            Wrap(
              spacing: 16,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StatBadge(label: 'Total', count: statistics.totalCustomers.toString(), color: Colors.blue),
                _StatBadge(label: 'Active', count: statistics.activeCustomers.toString(), color: Colors.green),
                _StatBadge(label: 'VIP', count: statistics.vipCustomers.toString(), color: Colors.purple),
                SizedBox(
                  width: 300,
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by Name, Code, or Phone...',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    ),
                    onChanged: (value) => ref.read(customerSearchProvider.notifier).updateQuery(value),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            // Data View Area
            Expanded(
              child: customerListState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('Error: $error')),
                data: (customers) {
                  if (customers.isEmpty) {
                    return const Center(child: Text('No customers found.'));
                  }
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      // Responsive Switching
                      if (constraints.maxWidth > 800) {
                        return CustomerTable(
                          customers: customers,
                          onEdit: (c) => _showCustomerForm(context, ref, c),
                          onDelete: (c) => _confirmDelete(context, ref, c),
                          onView: (c) => _showCustomerDetails(context, c),
                        );
                      } else {
                        return ListView.builder(
                          itemCount: customers.length,
                          itemBuilder: (context, index) {
                            return CustomerCard(
                              customer: customers[index],
                              onEdit: () => _showCustomerForm(context, ref, customers[index]),
                              onDelete: () => _confirmDelete(context, ref, customers[index]),
                              onView: () => _showCustomerDetails(context, customers[index]),
                            );
                          },
                        );
                      }
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  final String label;
  final String count;
  final Color color;

  const _StatBadge({required this.label, required this.count, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
          Text(count, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 20)),
        ],
      ),
    );
  }
}