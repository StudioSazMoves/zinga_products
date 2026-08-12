import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/warehouse_search_provider.dart';

// Screen එකත් එකම ෆෝල්ඩර් එකේ තියෙන නිසා කෙලින්ම නම විතරක් දැම්මා 👇
import 'warehouse_list.dart';
import 'warehouse_form.dart';

class WarehouseScreen extends ConsumerWidget {
  const WarehouseScreen({super.key});

  void _showAddWarehouseForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.85,
        child: Column(
          children: [
            AppBar(
              title: const Text('Add New Warehouse'),
              leading: const CloseButton(),
            ),
            Expanded(
              child: WarehouseForm(
                onSave: (newWarehouse) {
                  // TODO: Pass to provider to save
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Warehouses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {
              // TODO: Show Filter Drawer/Dialog
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(70),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SearchBar(
              hintText: 'Search warehouses by name or code...',
              leading: const Icon(Icons.search),
              onChanged: (value) {
                ref.read(warehouseSearchProvider.notifier).updateQuery(value);
              },
              trailing: [
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    ref.read(warehouseSearchProvider.notifier).clearSearch();
                  },
                )
              ],
            ),
          ),
        ),
      ),
      body: const WarehouseList(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddWarehouseForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Warehouse'),
      ),
    );
  }
}