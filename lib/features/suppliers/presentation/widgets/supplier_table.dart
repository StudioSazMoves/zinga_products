// lib/features/suppliers/presentation/widgets/supplier_table.dart

import 'package:flutter/material.dart';
import '../../domain/models/supplier_model.dart';
import '../../domain/models/supplier_status.dart';

class SupplierTable extends StatelessWidget {
  final List<SupplierModel> suppliers;
  final Function(SupplierModel) onEdit;
  final Function(SupplierModel) onDelete;
  final Function(SupplierModel) onView;

  const SupplierTable({
    super.key,
    required this.suppliers,
    required this.onEdit,
    required this.onDelete,
    required this.onView,
  });

  Color _getStatusColor(SupplierStatus status) {
    switch (status) {
      case SupplierStatus.active:
        return Colors.green;
      case SupplierStatus.inactive:
        return Colors.orange;
      case SupplierStatus.suspended:
      case SupplierStatus.blacklisted:
        return Colors.red;
      case SupplierStatus.archived:
        return Colors.grey;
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
              DataColumn(label: Text('Supplier Code', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Company Name', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Supplier Type', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Primary Phone', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Credit Limit', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
              DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
            ],
            rows: suppliers.map((supplier) {
              final statusColor = _getStatusColor(supplier.status);
              return DataRow(
                cells: [
                  DataCell(Text(supplier.supplierCode)),
                  DataCell(
                    InkWell(
                      onTap: () => onView(supplier),
                      child: Text(supplier.companyName, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  DataCell(Text(supplier.supplierType)),
                  DataCell(Text(supplier.contactInfo.primaryPhone)),
                  DataCell(Text('${supplier.currency} ${supplier.creditLimit.toStringAsFixed(2)}')),
                  DataCell(
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: statusColor.withValues(alpha: 0.5)),
                      ),
                      child: Text(
                        supplier.status.name.toUpperCase(),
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
                          onPressed: () => onView(supplier),
                          tooltip: 'View Profile',
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit_outlined, size: 20),
                          onPressed: () => onEdit(supplier),
                          tooltip: 'Edit Supplier',
                        ),
                        IconButton(
                          icon: Icon(Icons.delete_outline, size: 20, color: Theme.of(context).colorScheme.error),
                          onPressed: () => onDelete(supplier),
                          tooltip: 'Delete Supplier',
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