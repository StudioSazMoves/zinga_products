import 'package:flutter/material.dart';

class LowStockWidget extends StatelessWidget {
  const LowStockWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Dummy data for UI building. Ready to be replaced by Riverpod list.
    final lowStockItems = [
      {'name': 'Zinga Herbal Shampoo 200ml', 'sku': 'ZH-SH-200', 'available': 15, 'min': 50},
      {'name': 'Zinga Organic Green Tea', 'sku': 'ZO-GT-100', 'available': 8, 'min': 100},
      {'name': 'Aloe Vera Gel 50g', 'sku': 'ZA-VG-050', 'available': 2, 'min': 30},
      {'name': 'Natural Sandalwood Soap', 'sku': 'ZN-SS-120', 'available': 0, 'min': 200},
    ];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Low Stock Alerts',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text('View All'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: lowStockItems.length,
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = lowStockItems[index];
              final isOutOfStock = (item['available'] as int) == 0;

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isOutOfStock
                        ? theme.colorScheme.errorContainer
                        : Colors.orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    isOutOfStock ? Icons.warning : Icons.inventory_2_outlined,
                    color: isOutOfStock ? theme.colorScheme.error : Colors.orange,
                  ),
                ),
                title: Text(
                  item['name'] as String,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('SKU: ${item['sku']}'),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item['available']} Left',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isOutOfStock ? theme.colorScheme.error : Colors.orange,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Min: ${item['min']}',
                      style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}