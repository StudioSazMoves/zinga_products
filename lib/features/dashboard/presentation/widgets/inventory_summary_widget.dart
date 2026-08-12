import 'package:flutter/material.dart';
import '../providers/dashboard_constants.dart';

class InventorySummaryWidget extends StatelessWidget {
  const InventorySummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(DashboardConstants.cardBorderRadius),
        border: Border.all(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Inventory Status',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Icon(Icons.inventory_2_outlined, color: theme.colorScheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 24),
          _buildInventoryRow(context, 'Total Items in Stock', '12,450', theme.colorScheme.primary),
          const Divider(height: 24),
          _buildInventoryRow(context, 'Low Stock Alerts', '15 Items', Colors.orange),
          const Divider(height: 24),
          _buildInventoryRow(context, 'Out of Stock', '3 Items', theme.colorScheme.error),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              child: const Text('Manage Inventory'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryRow(BuildContext context, String title, String value, Color valueColor) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}