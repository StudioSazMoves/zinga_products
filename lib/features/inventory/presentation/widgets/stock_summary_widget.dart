import 'package:flutter/material.dart';
import 'inventory_statistics_card.dart';

class StockSummaryWidget extends StatelessWidget {
  const StockSummaryWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // In a real app, these values would come from Riverpod.
    // We use placeholders here for perfect UI compilation without errors.
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 2; // Mobile
        if (constraints.maxWidth > 1200) {
          crossAxisCount = 4; // Desktop
        } else if (constraints.maxWidth > 800) {
          crossAxisCount = 3; // Tablet
        }

        return GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.5,
          children: [
            InventoryStatisticsCard(
              title: 'Total Stock (Items)',
              value: '1,245,600',
              icon: Icons.inventory_2_outlined,
              color: theme.colorScheme.primary,
              subtitle: 'Across all warehouses',
            ),
            InventoryStatisticsCard(
              title: 'Out of Stock',
              value: '142',
              icon: Icons.remove_shopping_cart_outlined,
              color: theme.colorScheme.error,
              subtitle: 'SKUs require immediate action',
            ),
            InventoryStatisticsCard(
              title: 'Today\'s Movement',
              value: '+3,400',
              icon: Icons.sync_alt,
              color: Colors.green,
              subtitle: 'Inwards & Outwards',
            ),
            InventoryStatisticsCard(
              title: 'Damaged Stock',
              value: '84',
              icon: Icons.broken_image_outlined,
              color: Colors.orange,
              subtitle: 'Pending write-offs',
            ),
            InventoryStatisticsCard(
              title: 'Pending Transfers',
              value: '12',
              icon: Icons.local_shipping_outlined,
              color: Colors.blue,
              subtitle: 'In transit between stores',
            ),
            InventoryStatisticsCard(
              title: 'Reserved Stock',
              value: '4,520',
              icon: Icons.lock_outline,
              color: Colors.purple,
              subtitle: 'For pending e-commerce orders',
            ),
          ],
        );
      },
    );
  }
}