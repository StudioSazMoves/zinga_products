// lib/features/customers/presentation/widgets/customer_table.dart

import 'package:flutter/material.dart';
import '../../domain/models/customer_model.dart';
import '../../domain/models/customer_status.dart';

class CustomerTable extends StatelessWidget {
  final List<CustomerModel> customers;
  final Function(CustomerModel) onEdit;
  final Function(CustomerModel) onDelete;
  final Function(CustomerModel) onView;

  const CustomerTable({
    super.key,
    required this.customers,
    required this.onEdit,
    required this.onDelete,
    required this.onView,
  });

  Color _getStatusColor(CustomerStatus status) {
    switch (status) {
      case CustomerStatus.active:
        return Colors.green;
      case CustomerStatus.pending:
        return Colors.orange;
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowColor: WidgetStateProperty.all(Theme.of(context).colorScheme.surfaceContainerHighest),
            columns: const [
              DataColumn(label: Text('Customer Code', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Type', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Primary Phone', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Credit Limit', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: customers.map((customer) {
              final statusColor = _getStatusColor(customer.status);
              return DataRow(
                cells: [
                  DataCell(Text(customer.customerCode)),
                  DataCell(
                    InkWell(
                      onTap: () => onView(customer),
                      child: Text(customer.fullName, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  DataCell(Text(customer.customerType)),
                  DataCell(Text(customer.contactInfo.primaryPhone)),
                  DataCell(Text('Rs. ${customer.creditLimit.toStringAsFixed(2)}')),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        customer.status.name.toUpperCase(),
                        style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  DataCell(
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.visibility_outlined, size: 20),
                          onPressed: () => onView(customer),
                          tooltip: 'View Profile',
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => onEdit(customer),
                          tooltip: 'Edit Customer',
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                          onPressed: () => onDelete(customer),
                          tooltip: 'Delete Customer',
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}