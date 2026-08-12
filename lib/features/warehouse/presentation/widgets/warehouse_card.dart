import 'package:flutter/material.dart';

import '../../domain/models/warehouse_model.dart';
import '../../domain/models/warehouse_status_model.dart';
import '../../domain/models/warehouse_type_model.dart';

class WarehouseCard extends StatelessWidget {
  final WarehouseModel warehouse;
  final VoidCallback onView;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const WarehouseCard({
    super.key,
    required this.warehouse,
    required this.onView,
    required this.onEdit,
    required this.onDelete,
  });

  Color _getStatusColor(WarehouseStatus status) {
    switch (status) {
      case WarehouseStatus.active: return Colors.green;
      case WarehouseStatus.inactive: return Colors.grey;
      case WarehouseStatus.maintenance: return Colors.orange;
      case WarehouseStatus.closed: return Colors.red;
      case WarehouseStatus.archived: return Colors.blueGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    // අලුත් ක්‍රමය: .withValues(alpha: ...)
                    color: _getStatusColor(warehouse.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _getStatusColor(warehouse.status).withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    warehouse.status.displayName.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: _getStatusColor(warehouse.status),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_horiz),
                  onSelected: (value) {
                    if (value == 'view') onView();
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'view', child: Text('View Details')),
                    const PopupMenuItem(value: 'edit', child: Text('Edit Warehouse')),
                    const PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: theme.colorScheme.error)),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              warehouse.name,
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              warehouse.code,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const Spacer(),
            const Divider(),
            Row(
              children: [
                Icon(Icons.category_outlined, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    warehouse.type.displayName,
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${warehouse.location.city}, ${warehouse.location.country}',
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}