// lib/features/transfer/presentation/screens/warehouse_transfer_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zinga_products/features/transfer/presentation/providers/warehouse_transfer_provider.dart';
import 'package:zinga_products/features/transfer/presentation/widgets/warehouse_transfer_dialog.dart';
import 'package:zinga_products/features/transfer/presentation/widgets/warehouse_transfer_form.dart';

/// Professional Enterprise Warehouse Transfer Dashboard
class WarehouseTransferScreen extends ConsumerStatefulWidget {
  const WarehouseTransferScreen({super.key});

  @override
  ConsumerState<WarehouseTransferScreen> createState() => _WarehouseTransferScreenState();
}

class _WarehouseTransferScreenState extends ConsumerState<WarehouseTransferScreen> with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String _selectedStatus = 'All';
  int _currentPage = 1;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Approved':
        return Colors.blue;
      case 'Completed':
        return Colors.green;
      case 'Pending':
        return Colors.orange;
      case 'Cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final transfersAsync = ref.watch(warehouseTransferStreamProvider);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      body: Column(
        children: [
          // 1. Top App Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(bottom: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5))),
            ),
            child: Row(
              children: [
                Icon(Icons.warehouse_rounded, color: theme.colorScheme.primary, size: 28),
                const SizedBox(width: 12),
                Text(
                  'Warehouse Transfers',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                OutlinedButton.icon(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Exporting transfer logs to CSV/Excel...')),
                    );
                  },
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: const Text('Export'),
                ),
                const SizedBox(width: 12),
                FilledButton.icon(
                  onPressed: () {
                    WarehouseTransferDialog.show(
                      context: context,
                      title: 'Create Warehouse Transfer',
                      content: WarehouseTransferForm(
                        onSubmit: (data) async {
                          final repo = ref.read(warehouseTransferRepositoryProvider);
                          await repo.createTransfer(data);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Transfer created successfully in Firestore!')),
                            );
                          }
                        },
                      ),
                      onSubmit: () {},
                    );
                  },
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Create Transfer'),
                ),
              ],
            ),
          ),

          // Main Workspace
          Expanded(
            child: transfersAsync.when(
              // Loading State
              loading: () => const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Synchronizing enterprise logistics ledger from Firestore...'),
                  ],
                ),
              ),
              // Error State
              error: (err, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Failed to sync warehouse ledger: $err'),
                  ],
                ),
              ),
              data: (transfers) {
                final filteredTransfers = transfers.where((item) {
                  final id = item['id']?.toString() ?? '';
                  final from = item['from']?.toString() ?? '';
                  final to = item['to']?.toString() ?? '';
                  final matchesSearch = id.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                      from.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                      to.toLowerCase().contains(_searchQuery.toLowerCase());
                  final status = item['status']?.toString() ?? 'Pending';
                  final matchesStatus = _selectedStatus == 'All' || status == _selectedStatus;
                  return matchesSearch && matchesStatus;
                }).toList();

                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Statistics Cards
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isSmall = constraints.maxWidth < 800;
                            return GridView.count(
                              crossAxisCount: isSmall ? 2 : 5,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              childAspectRatio: isSmall ? 2.2 : 2.5,
                              children: [
                                _buildKpiCard(context, "Total Transfers", '${transfers.length}', Icons.local_shipping_outlined, Colors.blue),
                                _buildKpiCard(context, "Pending", '${transfers.where((t) => t['status'] == 'Pending').length}', Icons.hourglass_top_rounded, Colors.orange),
                                _buildKpiCard(context, "Approved", '${transfers.where((t) => t['status'] == 'Approved').length}', Icons.check_circle_outline_rounded, Colors.blueAccent),
                                _buildKpiCard(context, "Completed", '${transfers.where((t) => t['status'] == 'Completed').length}', Icons.task_alt_rounded, Colors.green),
                                _buildKpiCard(context, "Cancelled", '${transfers.where((t) => t['status'] == 'Cancelled').length}', Icons.cancel_outlined, Colors.red),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Search & Filters Bar
                        Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                SizedBox(
                                  width: 280,
                                  child: TextField(
                                    decoration: InputDecoration(
                                      hintText: 'Search transfers or ID...',
                                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                                      isDense: true,
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onChanged: (val) => setState(() => _searchQuery = val),
                                  ),
                                ),
                                DropdownButtonHideUnderline(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    decoration: BoxDecoration(
                                      border: Border.all(color: theme.colorScheme.outlineVariant),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: DropdownButton<String>(
                                      value: _selectedStatus,
                                      items: ['All', 'Pending', 'Approved', 'Completed', 'Cancelled']
                                          .map((s) => DropdownMenuItem(value: s, child: Text('Status: $s')))
                                          .toList(),
                                      onChanged: (val) => setState(() => _selectedStatus = val!),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Data Table
                        Card(
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                          ),
                          child: filteredTransfers.isEmpty
                              ? Padding(
                            padding: const EdgeInsets.all(64),
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey.shade400),
                                  const SizedBox(height: 16),
                                  const Text('No warehouse transfers found matching criteria.', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          )
                              : Column(
                            children: [
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  headingRowColor: WidgetStateProperty.all(theme.colorScheme.surfaceContainerHigh.withValues(alpha: 0.5)),
                                  columns: const [
                                    DataColumn(label: Text('Transfer Number', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('From', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('To', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Created By', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                                    DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                                  ],
                                  rows: filteredTransfers.map((item) {
                                    final status = item['status'] ?? 'Pending';
                                    return DataRow(
                                      cells: [
                                        DataCell(Text(item['id'] ?? '', style: const TextStyle(fontWeight: FontWeight.w600))),
                                        DataCell(Text(item['date'] ?? '')),
                                        DataCell(Text(item['from'] ?? '')),
                                        DataCell(Text(item['to'] ?? '')),
                                        DataCell(Text(item['creator'] ?? '')),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(status).withValues(alpha: 0.1),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              status,
                                              style: TextStyle(color: _getStatusColor(status), fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              IconButton(
                                                icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red),
                                                tooltip: 'Delete Transfer',
                                                onPressed: () async {
                                                  final repo = ref.read(warehouseTransferRepositoryProvider);
                                                  await repo.deleteTransfer(item['id']);
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                              const Divider(height: 1),
                              // Pagination Footer
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Showing 1-${filteredTransfers.length} of ${filteredTransfers.length} entries', style: const TextStyle(color: Colors.grey)),
                                    Row(
                                      children: [
                                        OutlinedButton(
                                          onPressed: _currentPage > 1 ? () => setState(() => _currentPage--) : null,
                                          child: const Text('Previous'),
                                        ),
                                        const SizedBox(width: 8),
                                        OutlinedButton(
                                          onPressed: () => setState(() => _currentPage++),
                                          child: const Text('Next'),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}