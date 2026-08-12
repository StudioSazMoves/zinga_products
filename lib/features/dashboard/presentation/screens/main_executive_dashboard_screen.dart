// lib/features/dashboard/presentation/screens/main_executive_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// Screens
import '../../../../core/offline/offline_sync_screen.dart';
import '../../../../features/inventory/presentation/screens/inventory_management_screen.dart';
import '../../../../features/pos/presentation/screens/barcode_pos_screen.dart';
import '../../../../features/procurement/presentation/screens/purchase_order_screen.dart';
import '../../../../features/hr/presentation/screens/hr_payroll_screen.dart';
// 🔴 මෙන්න මේ Import එක තමයි අපි අලුතින් හදපු තැනට හරියටම දුන්නේ
import '../../../../core/offline/presentation/screens/sync_screen.dart';
import '../../../../features/media/presentation/screens/media_hub_screen.dart';
import '../../../../features/orders/presentation/screens/order_management_screen.dart';

// Core & Widgets
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/widgets/notification_badge.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../search/presentation/widgets/spotlight_search_dialog.dart';
import '../../../search/presentation/controllers/spotlight_controller.dart';

class MainExecutiveDashboardScreen extends ConsumerStatefulWidget {
  const MainExecutiveDashboardScreen({super.key});

  @override
  ConsumerState<MainExecutiveDashboardScreen> createState() => _MainExecutiveDashboardScreenState();
}

class _MainExecutiveDashboardScreenState extends ConsumerState<MainExecutiveDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const MegaExecutiveOverviewScreen(),
    const OrderManagementScreen(),
    const BarcodePosScreen(),
    const PlaceholderAdminScreen(title: 'Global Supplier Tracking', icon: Icons.flight_takeoff_rounded),
    const PurchaseOrderScreen(),
    const PlaceholderAdminScreen(title: 'Loyalty & Rewards', icon: Icons.stars_rounded),
    const InventoryManagementScreen(),
    const MediaHubScreen(),
    const HrPayrollScreen(),
    const PlaceholderAdminScreen(title: 'Profit & Expense Analytics', icon: Icons.analytics_rounded),
    const SyncScreen(), // 🔴 මෙතනත් නම හරියටම හැදුවා (OfflineSyncScreen වෙනුවට SyncScreen)
  ];

  final List<Map<String, dynamic>> _menuItems = [
    {'icon': Icons.dashboard_rounded, 'label': 'Overview'},
    {'icon': Icons.shopping_cart_checkout_rounded, 'label': 'Orders'},
    {'icon': Icons.point_of_sale_rounded, 'label': 'POS/Invoice'},
    {'icon': Icons.flight_takeoff_rounded, 'label': 'Suppliers'},
    {'icon': Icons.local_shipping_rounded, 'label': 'Procure'},
    {'icon': Icons.stars_rounded, 'label': 'Loyalty'},
    {'icon': Icons.inventory_2_rounded, 'label': 'Inventory'},
    {'icon': Icons.perm_media_rounded, 'label': 'Media Hub'},
    {'icon': Icons.badge_rounded, 'label': 'HR & Pay'},
    {'icon': Icons.analytics_rounded, 'label': 'Analytics'},
    {'icon': Icons.cloud_sync_rounded, 'label': 'Sync'},
  ];

  void _openSpotlightSearch() {
    ref.read(searchQueryProvider.notifier).clear();
    showDialog(
      context: context,
      barrierColor: Colors.black.withAlpha(180),
      builder: (context) => const SpotlightSearchDialog(),
    );
  }

  void _onMenuTapped(int index, bool isMobile) {
    setState(() => _selectedIndex = index);
    if (isMobile) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color bgDark = const Color(0xFF0A0A0A);
    final Color surfaceDark = const Color(0xFF141414);
    final Color bgLight = const Color(0xFFF9F9F9);
    final Color surfaceLight = Colors.white;

    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 900;

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyK, control: true): _openSpotlightSearch,
      },
      child: Focus(
        autofocus: true,
        child: Scaffold(
          backgroundColor: isDark ? bgDark : bgLight,
          drawer: isMobile ? Drawer(
            backgroundColor: isDark ? surfaceDark : surfaceLight,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                DrawerHeader(
                  decoration: BoxDecoration(border: Border(bottom: BorderSide(color: isDark ? Colors.white10 : Colors.black12))),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const AppLogo(height: 50),
                      const SizedBox(height: 8),
                      Text('ZINGA ERP', style: TextStyle(color: primaryGold, fontWeight: FontWeight.bold, fontSize: 14, letterSpacing: 1.2)),
                    ],
                  ),
                ),
                ..._menuItems.asMap().entries.map((entry) {
                  final idx = entry.key;
                  final item = entry.value;
                  final isSelected = _selectedIndex == idx;
                  return ListTile(
                    leading: Icon(item['icon'], color: isSelected ? primaryGold : (isDark ? Colors.white38 : Colors.black38)),
                    title: Text(item['label'], style: TextStyle(color: isSelected ? primaryGold : (isDark ? Colors.white : Colors.black87), fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                    selected: isSelected,
                    onTap: () => _onMenuTapped(idx, true),
                  );
                }),
              ],
            ),
          ) : null,
          appBar: AppBar(
            title: isMobile ? const AppLogo(height: 25) : const AppLogo(height: 35),
            backgroundColor: isDark ? bgDark : surfaceLight,
            elevation: 0,
            iconTheme: IconThemeData(color: primaryGold),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1.0),
              child: Container(color: isDark ? Colors.white10 : Colors.black12, height: 1.0),
            ),
            actions: [
              if (!isMobile)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, borderRadius: BorderRadius.circular(8), border: Border.all(color: primaryGold.withAlpha(50))),
                  child: InkWell(
                    onTap: _openSpotlightSearch,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded, color: isDark ? Colors.white70 : Colors.black54, size: 18),
                          const SizedBox(width: 8),
                          Text('Search (Ctrl+K)', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                ),
              if (isMobile)
                IconButton(icon: Icon(Icons.search_rounded, color: primaryGold), onPressed: _openSpotlightSearch),

              IconButton(icon: Icon(isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded), color: isDark ? primaryGold : Colors.black87, onPressed: () => ref.read(themeProvider.notifier).toggleTheme()),
              if (!isMobile) const NotificationBadge(),
              const SizedBox(width: 8),
              IconButton(icon: const Icon(Icons.power_settings_new_rounded), color: isDark ? Colors.redAccent : Colors.red, onPressed: () => FirebaseAuth.instance.signOut()),
              const SizedBox(width: 8),
            ],
          ),
          body: Row(
            children: [
              if (!isMobile) ...[
                Container(
                  width: 240,
                  color: isDark ? surfaceDark : surfaceLight,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                        decoration: BoxDecoration(
                          border: Border(bottom: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                color: Colors.transparent,
                                border: Border.all(color: primaryGold.withAlpha(80), width: 1.5),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: const AppLogo(height: 70),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'ZINGA ERP',
                              style: TextStyle(
                                color: isDark ? Colors.white : Colors.black87,
                                fontWeight: FontWeight.w900,
                                fontSize: 16,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: primaryGold.withAlpha(30),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'ADMIN PORTAL',
                                style: TextStyle(
                                  color: primaryGold,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 9,
                                  letterSpacing: 1.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _menuItems.length,
                          itemBuilder: (context, index) {
                            final item = _menuItems[index];
                            final isSelected = _selectedIndex == index;

                            return ListTile(
                              leading: Icon(
                                item['icon'],
                                color: isSelected ? primaryGold : (isDark ? Colors.white54 : Colors.black54),
                              ),
                              title: Text(
                                item['label'],
                                style: TextStyle(
                                  color: isSelected ? primaryGold : (isDark ? Colors.white : Colors.black87),
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  fontSize: 14,
                                ),
                              ),
                              selected: isSelected,
                              selectedTileColor: primaryGold.withAlpha(20),
                              onTap: () => _onMenuTapped(index, false),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                VerticalDivider(width: 1, thickness: 1, color: isDark ? Colors.white10 : Colors.black12),
              ],
              Expanded(
                child: IndexedStack(
                  index: _selectedIndex,
                  children: _screens,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =========================================================================
// Low Stock Alert Banner Widget
// =========================================================================
class _LowStockAlertBanner extends StatelessWidget {
  const _LowStockAlertBanner();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('products').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();

        List<String> lowStockItems = [];

        for (var doc in snapshot.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final int stock = (data['stock'] ?? data['qty'] ?? data['quantity'] ?? 100) is int
              ? (data['stock'] ?? data['qty'] ?? data['quantity'] ?? 100)
              : int.tryParse(data['stock']?.toString() ?? '100') ?? 100;

          if (stock < 5) {
            lowStockItems.add(data['name'] ?? 'Unknown Product');
          }
        }

        if (lowStockItems.isEmpty) return const SizedBox.shrink();

        return Container(
          margin: const EdgeInsets.only(bottom: 24),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.redAccent.withAlpha(20),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.redAccent.withAlpha(50)),
          ),
          child: Row(
            children: [
              const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 28),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Low Stock Alert! ⚠️', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text('Items running out: ${lowStockItems.join(", ")}', style: TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                child: const Text('Restock Now', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        );
      },
    );
  }
}

// =========================================================================
// Mega Executive Overview
// =========================================================================
class MegaExecutiveOverviewScreen extends StatelessWidget {
  const MegaExecutiveOverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color cardColor = isDark ? const Color(0xFF141414) : Colors.white;
    final isMobile = MediaQuery.of(context).size.width < 900;

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('orders').snapshots(),
      builder: (context, snapshot) {
        double totalRevenue = 0;
        int pendingOrders = 0;
        int totalOrders = 0;
        int deliveredOrders = 0;

        if (snapshot.hasData) {
          final orders = snapshot.data!.docs;
          totalOrders = orders.length;

          for (var doc in orders) {
            final data = doc.data() as Map<String, dynamic>;
            final status = data['status'] ?? 'Pending';
            final amount = (data['totalAmount'] ?? 0).toDouble();

            if (status != 'Cancelled') totalRevenue += amount;
            if (status == 'Pending') pendingOrders++;
            if (status == 'Delivered') deliveredOrders++;
          }
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SingleChildScrollView(
            padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                isMobile ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Enterprise Command Center 🚀', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    const SizedBox(height: 8),
                    Text("Live Overview: Analytics & Operations.", style: TextStyle(fontSize: 14, color: isDark ? Colors.white54 : Colors.black54)),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {},
                        icon: const Icon(Icons.refresh_rounded, color: Colors.black87),
                        label: const Text('Live Sync Active', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(backgroundColor: primaryGold, padding: const EdgeInsets.symmetric(vertical: 16)),
                      ),
                    ),
                  ],
                ) : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Enterprise Command Center 🚀', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                        const SizedBox(height: 4),
                        Text("Live Overview: Analytics, Orders & Operations.", style: TextStyle(fontSize: 16, color: isDark ? Colors.white54 : Colors.black54)),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.sensors_rounded, color: Colors.black87),
                      label: const Text('Live Database Connected', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(backgroundColor: primaryGold, padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
                    ),
                  ],
                ),

                SizedBox(height: isMobile ? 24 : 32),

                const _LowStockAlertBanner(),

                isMobile ? Column(
                  children: [
                    _buildStatCard('Gross Revenue', 'Rs. ${totalRevenue.toStringAsFixed(0)}', Icons.account_balance_wallet_rounded, Colors.blueAccent, cardColor, isDark),
                    const SizedBox(height: 16),
                    _buildStatCard('Pending Orders', '$pendingOrders', Icons.pending_actions_rounded, Colors.orangeAccent, cardColor, isDark),
                    const SizedBox(height: 16),
                    _buildStatCard('Delivered Orders', '$deliveredOrders', Icons.local_shipping_rounded, Colors.green, cardColor, isDark),
                    const SizedBox(height: 16),
                    _buildStatCard('Total Orders', '$totalOrders', Icons.shopping_cart_rounded, primaryGold, cardColor, isDark),
                  ],
                ) : Row(
                  children: [
                    Expanded(child: _buildStatCard('Gross Revenue', 'Rs. ${totalRevenue.toStringAsFixed(0)}', Icons.account_balance_wallet_rounded, Colors.blueAccent, cardColor, isDark)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('Pending Orders', '$pendingOrders', Icons.pending_actions_rounded, Colors.orangeAccent, cardColor, isDark)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('Delivered Orders', '$deliveredOrders', Icons.local_shipping_rounded, Colors.green, cardColor, isDark)),
                    const SizedBox(width: 16),
                    Expanded(child: _buildStatCard('Total Orders', '$totalOrders', Icons.shopping_cart_rounded, primaryGold, cardColor, isDark)),
                  ],
                ),

                SizedBox(height: isMobile ? 24 : 32),

                isMobile ? Column(
                  children: [
                    _buildChartSection(cardColor, isDark, primaryGold),
                    const SizedBox(height: 16),
                    _buildSupplierSection(cardColor, isDark, primaryGold),
                  ],
                ) : Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildChartSection(cardColor, isDark, primaryGold)),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _buildSupplierSection(cardColor, isDark, primaryGold)),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildChartSection(Color cardColor, bool isDark, Color primaryGold) {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Profit vs Expense Analysis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
          const SizedBox(height: 16),
          Expanded(
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: 150,
                barTouchData: BarTouchData(enabled: true),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: true, getTitlesWidget: (value, meta) => Padding(padding: const EdgeInsets.only(top: 8.0), child: Text(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][value.toInt() % 7], style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 10)))),
                  ),
                  leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: [
                  _makeDoubleBarGroup(0, 90, 40, primaryGold),
                  _makeDoubleBarGroup(1, 110, 50, primaryGold),
                  _makeDoubleBarGroup(2, 80, 60, primaryGold),
                  _makeDoubleBarGroup(3, 130, 45, primaryGold),
                  _makeDoubleBarGroup(4, 100, 30, primaryGold),
                  _makeDoubleBarGroup(5, 140, 70, primaryGold),
                  _makeDoubleBarGroup(6, 120, 50, primaryGold),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupplierSection(Color cardColor, bool isDark, Color primaryGold) {
    return Container(
      height: 400,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Sourcing & Shipments', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
          const SizedBox(height: 16),
          _buildSupplierRow('Alibaba', 'Raw Materials', 'In 4 Days', Colors.orange, isDark),
          _buildSupplierRow('AliExpress', 'Packaging Boxes', 'In Transit', Colors.redAccent, isDark),
          _buildSupplierRow('Local Supplier', 'Glass Jars', 'Delivered', Colors.green, isDark),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(side: BorderSide(color: primaryGold)),
              child: Text('Track Shipments', style: TextStyle(color: primaryGold)),
            ),
          )
        ],
      ),
    );
  }

  BarChartGroupData _makeDoubleBarGroup(int x, double revenue, double expense, Color gold) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(toY: revenue, color: gold, width: 10, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
        BarChartRodData(toY: expense, color: Colors.redAccent, width: 10, borderRadius: const BorderRadius.vertical(top: Radius.circular(4))),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color iconColor, Color bgColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 13, fontWeight: FontWeight.w600)),
              Icon(icon, color: iconColor, size: 24),
            ],
          ),
          const SizedBox(height: 12),
          Text(value, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 24, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSupplierRow(String platform, String item, String status, Color statusColor, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
            child: Icon(Icons.inventory_rounded, size: 16, color: isDark ? Colors.white70 : Colors.black54),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(platform, style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
                Text(item, style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 11), maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withAlpha(20), borderRadius: BorderRadius.circular(8), border: Border.all(color: statusColor.withAlpha(50))),
            child: Text(status, style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class PlaceholderAdminScreen extends StatelessWidget {
  final String title;
  final IconData icon;

  const PlaceholderAdminScreen({super.key, required this.title, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Scaffold(backgroundColor: Colors.transparent, body: Center(child: Text('$title Coming Soon...', style: const TextStyle(color: Colors.grey))));
  }
}