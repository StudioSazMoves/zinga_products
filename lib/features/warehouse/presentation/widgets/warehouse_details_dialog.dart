import 'package:flutter/material.dart';
import '../../domain/models/warehouse_model.dart';
import '../../domain/models/warehouse_status_model.dart';
import '../../domain/models/warehouse_type_model.dart';

class WarehouseDetailsDialog extends StatelessWidget {
  final WarehouseModel warehouse;

  const WarehouseDetailsDialog({super.key, required this.warehouse});

  Widget _buildSectionHeader(String title, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          Expanded(
            child: Text(value, style: theme.textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(warehouse.name, overflow: TextOverflow.ellipsis)),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          )
        ],
      ),
      content: SizedBox(
        width: 600, // Max width for Desktop/Tablet
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('General Information', theme),
              _buildDetailRow('Code', warehouse.code, theme),
              _buildDetailRow('Type', warehouse.type.displayName, theme),
              _buildDetailRow('Status', warehouse.status.displayName, theme),
              if (warehouse.description != null && warehouse.description!.isNotEmpty)
                _buildDetailRow('Description', warehouse.description!, theme),

              _buildSectionHeader('Location', theme),
              _buildDetailRow('Address', warehouse.location.address, theme),
              _buildDetailRow('City/Province', '${warehouse.location.city}, ${warehouse.location.province}', theme),
              _buildDetailRow('Country', warehouse.location.country, theme),

              _buildSectionHeader('Management & Specs', theme),
              _buildDetailRow('Manager', warehouse.managerName ?? 'Unassigned', theme),
              _buildDetailRow('Contact', warehouse.phone ?? 'N/A', theme),
              _buildDetailRow('Capacity', '${warehouse.storageCapacity} sq.ft', theme),
              _buildDetailRow('Climate Control', 'Temp: ${warehouse.isTemperatureControlled ? "Yes" : "No"} | Humidity: ${warehouse.isHumidityControlled ? "Yes" : "No"}', theme),
            ],
          ),
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}