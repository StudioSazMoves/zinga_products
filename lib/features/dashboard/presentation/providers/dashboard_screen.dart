import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

// --- ඔයාගේ ෆෝල්ඩර් එකට හරියටම ගැලපෙන Imports ටික ---

// මේ ෆයිල්ස් තියෙන්නේ Screen එක තියෙන ෆෝල්ඩර් එකේමයි (providers folder)
import 'dashboard_constants.dart';
import 'dashboard_state.dart';
import 'dashboard_provider.dart';

// Widgets තියෙන්නේ පියවරක් පස්සට ගියාම තියෙන widgets ෆෝල්ඩර් එකෙයි
import '../widgets/dashboard_header.dart';
import '../widgets/statistics_card.dart';
import '../widgets/sales_summary_widget.dart';
import '../widgets/recent_orders_widget.dart';
import '../widgets/company_information_widget.dart';
import '../widgets/inventory_summary_widget.dart';
import '../widgets/pending_tasks_widget.dart';
// -------------------------------------------------------------

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardState = ref.watch(dashboardProvider);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: dashboardState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => _buildErrorState(context, ref, theme),
        data: (data) {
          if (data.totalRevenue == 0 && data.totalOrders == 0) {
            return _buildEmptyState(context, ref, theme);
          }
          return _buildDashboardContent(context, ref, data);
        },
      ),
    );
  }

  Widget _buildDashboardContent(BuildContext context, WidgetRef ref, DashboardState data) {
    return RefreshIndicator(
      onRefresh: () => ref.read(dashboardProvider.notifier).refresh(),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DashboardConstants.screenPadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DashboardHeader(
              userName: 'Admin User',
              onPrimaryAction: () {},
            ),
            const SizedBox(height: DashboardConstants.gridSpacing),
            _buildStatisticsGrid(context, data),
            const SizedBox(height: DashboardConstants.gridSpacing),
            LayoutBuilder(
              builder: (context, constraints) {
                final isDesktop = constraints.maxWidth > 1024;
                if (isDesktop) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 2,
                        child: Column(
                          children: const [
                            SalesSummaryWidget(),
                            SizedBox(height: DashboardConstants.gridSpacing),
                            RecentOrdersWidget(),
                          ],
                        ),
                      ),
                      const SizedBox(width: DashboardConstants.gridSpacing),
                      Expanded(
                        flex: 1,
                        child: Column(
                          children: const [
                            CompanyInformationWidget(),
                            SizedBox(height: DashboardConstants.gridSpacing),
                            InventorySummaryWidget(),
                            SizedBox(height: DashboardConstants.gridSpacing),
                            PendingTasksWidget(),
                          ],
                        ),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    children: const [
                      SalesSummaryWidget(),
                      SizedBox(height: DashboardConstants.gridSpacing),
                      CompanyInformationWidget(),
                      SizedBox(height: DashboardConstants.gridSpacing),
                      RecentOrdersWidget(),
                      SizedBox(height: DashboardConstants.gridSpacing),
                      InventorySummaryWidget(),
                      SizedBox(height: DashboardConstants.gridSpacing),
                      PendingTasksWidget(),
                    ],
                  );
                }
              },
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsGrid(BuildContext context, DashboardState data) {
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ');
    final numberFormat = NumberFormat.compact();

    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 1;
        if (constraints.maxWidth > 1200) {
          crossAxisCount = 4;
        } else if (constraints.maxWidth > 800) {
          crossAxisCount = 2;
        }

        return GridView.count(
          crossAxisCount: crossAxisCount,
          crossAxisSpacing: DashboardConstants.gridSpacing,
          mainAxisSpacing: DashboardConstants.gridSpacing,
          childAspectRatio: 2.2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            StatisticsCard(
              title: DashboardConstants.revenueTitle,
              value: currencyFormat.format(data.totalRevenue),
              icon: Icons.account_balance_wallet_rounded,
              iconColor: Colors.green,
              trend: '+12.5%',
            ),
            StatisticsCard(
              title: DashboardConstants.ordersTitle,
              value: numberFormat.format(data.totalOrders),
              icon: Icons.shopping_bag_rounded,
              iconColor: Colors.blue,
              trend: '+5.2%',
            ),
            StatisticsCard(
              title: DashboardConstants.pendingOrdersTitle,
              value: data.pendingOrders.toString(),
              icon: Icons.pending_actions_rounded,
              iconColor: Colors.amber,
              isAlert: data.pendingOrders > 20,
            ),
            StatisticsCard(
              title: DashboardConstants.lowStockTitle,
              value: data.lowStockAlerts.toString(),
              icon: Icons.inventory_2_rounded,
              iconColor: Colors.redAccent,
              isAlert: data.lowStockAlerts > 0,
            ),
          ],
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: theme.colorScheme.errorContainer.withValues(alpha: 0.3),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.cloud_off_rounded, size: 48, color: theme.colorScheme.error),
          ),
          const SizedBox(height: 24),
          Text('Connection Lost', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Unable to load dashboard data. Please check your network.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => ref.read(dashboardProvider.notifier).refresh(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref, ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.dashboard_customize_rounded, size: 64, color: theme.colorScheme.primary.withValues(alpha: 0.5)),
          const SizedBox(height: 24),
          Text('Welcome to ZINGA ERP!', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Your dashboard is empty. Start by adding your first product.',
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Product'),
          ),
        ],
      ),
    );
  }
}