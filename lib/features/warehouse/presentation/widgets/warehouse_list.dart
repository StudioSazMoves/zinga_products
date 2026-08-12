import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/warehouse_list_provider.dart';
import 'warehouse_card.dart';
import 'warehouse_details_dialog.dart';

class WarehouseList extends ConsumerStatefulWidget {
  const WarehouseList({super.key});

  @override
  ConsumerState<WarehouseList> createState() => _WarehouseListState();
}

class _WarehouseListState extends ConsumerState<WarehouseList> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(warehouseListProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final warehouseState = ref.watch(warehouseListProvider);

    return warehouseState.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
      data: (warehouses) {
        if (warehouses.isEmpty) {
          return const Center(child: Text('No warehouses found.'));
        }

        return RefreshIndicator(
          onRefresh: () => ref.read(warehouseListProvider.notifier).refresh(),
          child: LayoutBuilder(
            builder: (context, constraints) {
              int crossAxisCount = 1;

              // අලුත් ක්‍රමය: { } වරහන් දැම්මා
              if (constraints.maxWidth > 1200) {
                crossAxisCount = 4;
              } else if (constraints.maxWidth > 800) {
                crossAxisCount = 3;
              } else if (constraints.maxWidth > 600) {
                crossAxisCount = 2;
              }

              return GridView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: crossAxisCount,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
                itemCount: warehouses.length + (ref.read(warehouseListProvider.notifier).hasMore ? 1 : 0),
                itemBuilder: (context, index) {
                  if (index == warehouses.length) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final warehouse = warehouses[index];
                  return WarehouseCard(
                    warehouse: warehouse,
                    onView: () {
                      showDialog(
                        context: context,
                        builder: (context) => WarehouseDetailsDialog(warehouse: warehouse),
                      );
                    },
                    onEdit: () {
                      // TODO: Open Edit Form Side Panel/Dialog
                    },
                    onDelete: () {
                      // TODO: Call Delete Provider Action
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}