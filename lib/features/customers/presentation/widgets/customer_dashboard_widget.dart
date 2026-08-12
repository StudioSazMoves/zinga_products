// lib/features/customers/presentation/widgets/customer_dashboard_widget.dart

import 'package:flutter/material.dart';
import '../../domain/models/customer_purchase_summary.dart';

/// A Responsive Enterprise Dashboard Widget displaying customer analytics.
class CustomerDashboardWidget extends StatelessWidget {
  final int totalCustomers;
  final int vipCustomers;
  final int inactiveCustomers;
  final double monthlySalesRevenue;
  final List<CustomerPurchaseSummary> topCustomers;
  final VoidCallback onRefresh;

  const CustomerDashboardWidget({
    super.key,
    this.totalCustomers = 0,
    this.vipCustomers = 0,
    this.inactiveCustomers = 0,
    this.monthlySalesRevenue = 0.0,
    this.topCustomers = const [],
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 800;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Analytics Overview',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    onPressed: onRefresh,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Refresh Data',
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Key Performance Indicators (KPI) Cards
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildKpiCard(context, 'Total Customers', totalCustomers.toString(), Icons.people_alt, Colors.blue),
                  _buildKpiCard(context, 'VIP Customers', vipCustomers.toString(), Icons.star, Colors.orange),
                  _buildKpiCard(context, 'Inactive Customers', inactiveCustomers.toString(), Icons.person_off, Colors.red),
                  _buildKpiCard(context, 'Monthly Sales', 'Rs. ${monthlySalesRevenue.toStringAsFixed(2)}', Icons.trending_up, Colors.green),
                ],
              ),

              const SizedBox(height: 32),

              // Top Customers Table/List
              Text(
                'Top Performing Customers',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),

              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                ),
                child: topCustomers.isEmpty
                    ? const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: Text('No purchase data available yet.')),
                )
                    : isDesktop
                    ? _buildDesktopTable(context)
                    : _buildMobileList(context),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildKpiCard(BuildContext context, String title, String value, IconData icon, Color color) {
    return Container(
      width: 240,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.grey[600])),
              Icon(icon, color: color, size: 24),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(BuildContext context) {
    return DataTable(
      headingRowColor: WidgetStateProperty.all(Theme.of(context).colorScheme.surfaceContainerHighest),
      columns: const [
        DataColumn(label: Text('Customer ID', style: TextStyle(fontWeight: FontWeight.bold))),
        DataColumn(label: Text('Total Orders', style: TextStyle(fontWeight: FontWeight.bold))),
        DataColumn(label: Text('Avg Order Value', style: TextStyle(fontWeight: FontWeight.bold))),
        DataColumn(label: Text('Total Spent', style: TextStyle(fontWeight: FontWeight.bold))),
      ],
      rows: topCustomers.map((customer) {
        return DataRow(
          cells: [
            DataCell(Text(customer.customerId)),
            DataCell(Text(customer.totalOrders.toString())),
            DataCell(Text('Rs. ${customer.averageOrderValue.toStringAsFixed(2)}')),
            DataCell(Text('Rs. ${customer.totalSpent.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green))),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildMobileList(BuildContext context) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: topCustomers.length,
      separatorBuilder: (context, index) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final customer = topCustomers[index];
        return ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.blue.withValues(alpha: 0.1),
            child: const Icon(Icons.person, color: Colors.blue),
          ),
          title: Text(customer.customerId, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${customer.totalOrders} Orders'),
          trailing: Text(
            'Rs. ${customer.totalSpent.toStringAsFixed(2)}',
            style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 14),
          ),
        );
      },
    );
  }
}