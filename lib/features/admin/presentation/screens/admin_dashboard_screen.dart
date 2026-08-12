// lib/features/admin/presentation/screens/admin_dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'admin_products_screen.dart';
import 'admin_orders_screen.dart';
import 'admin_customers_screen.dart';
import 'admin_analytics_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkGreen = const Color(0xFF0F3E21);
  final Color bgColor = const Color(0xFFF4F6F8);

  // Currency Formatter
  final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: darkGreen,
        elevation: 0,
        title: Row(
          children: [
            Icon(Icons.admin_panel_settings_rounded, color: primaryGold, size: 28),
            const SizedBox(width: 12),
            const Text(
              'ZINGA ADMIN',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, letterSpacing: 2.0),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active_rounded, color: Colors.white),
            onPressed: () {},
          ),
          const SizedBox(width: 16),
          CircleAvatar(
            backgroundColor: primaryGold,
            child: const Icon(Icons.person, color: Colors.black),
          ),
          const SizedBox(width: 24),
        ],
      ),

      // 🔴 Admin Sidebar Menu
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: darkGreen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(radius: 30, backgroundColor: primaryGold, child: const Icon(Icons.shield_rounded, size: 30, color: Colors.black)),
                  const SizedBox(height: 12),
                  const Text('Admin Workspace', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('cns.healthyexperts@gmail.com', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 12)),
                ],
              ),
            ),

            _buildDrawerItem(Icons.dashboard_rounded, 'Dashboard', true, () {
              Navigator.pop(context);
            }),

            _buildDrawerItem(Icons.shopping_cart_rounded, 'Orders', false, () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminOrdersScreen()));
            }),

            _buildDrawerItem(Icons.inventory_2_rounded, 'Products', false, () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminProductsScreen()));
            }),

            _buildDrawerItem(Icons.people_alt_rounded, 'Customers', false, () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminCustomersScreen()));
            }),

            _buildDrawerItem(Icons.analytics_rounded, 'Analytics', false, () {
              Navigator.pop(context);
              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminAnalyticsScreen()));
            }),

            const Divider(),
            _buildDrawerItem(Icons.settings_rounded, 'Settings', false, () {}),
            _buildDrawerItem(Icons.logout_rounded, 'Logout', false, () {}, isRed: true),
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Welcome back, Admin 👋', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.w900, color: Colors.black87)),
              const SizedBox(height: 8),
              Text('Here is what\'s happening with your store today.', style: TextStyle(color: Colors.grey.shade600, fontSize: 16)),
              const SizedBox(height: 32),

              // 🔴 Real-time Data Streams
              StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('orders').snapshots(),
                  builder: (context, orderSnapshot) {
                    return StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance.collection('customers').snapshots(),
                        builder: (context, customerSnapshot) {
                          // 🔴 අලුත්: Loading Circle එකට Size එකක් දුන්නා, දැන් කවදාවත් Crash වෙන්නේ නෑ!
                          if (!orderSnapshot.hasData || !customerSnapshot.hasData) {
                            return SizedBox(
                                height: 300,
                                child: Center(child: CircularProgressIndicator(color: primaryGold))
                            );
                          }

                          final orders = orderSnapshot.data!.docs;
                          final customers = customerSnapshot.data!.docs;

                          double totalRevenue = 0;
                          int pendingOrders = 0;

                          for (var doc in orders) {
                            final data = doc.data() as Map<String, dynamic>;

                            // 🔴 අලුත්: Database එකේ පරණ Test Orders තියෙනවා නම් ඒවත් Crash නොවී පේන්න හැදුවා!
                            if (data['status'] == 'Delivered') {
                              double amount = 0;
                              if (data['totalAmount'] != null) {
                                amount = double.tryParse(data['totalAmount'].toString()) ?? 0.0;
                              }
                              totalRevenue += amount;
                            }
                            if (data['status'] == 'Pending') {
                              pendingOrders++;
                            }
                          }

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // 1. Summary Cards Grid
                              GridView.count(
                                crossAxisCount: isMobile ? 1 : 4,
                                crossAxisSpacing: 20,
                                mainAxisSpacing: 20,
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                childAspectRatio: isMobile ? 2.5 : 1.5,
                                children: [
                                  _buildStatCard('Total Revenue', currencyFormat.format(totalRevenue), Icons.account_balance_wallet_rounded, Colors.green),
                                  _buildStatCard('Total Orders', '${orders.length}', Icons.shopping_bag_rounded, Colors.blue),
                                  _buildStatCard('Pending Orders', '$pendingOrders', Icons.pending_actions_rounded, Colors.orange),
                                  _buildStatCard('Total Customers', '${customers.length}', Icons.people_alt_rounded, Colors.purple),
                                ],
                              ),

                              const SizedBox(height: 40),

                              // 2. Recent Orders Section
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text('Recent Orders 📦', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                                        TextButton(
                                            onPressed: () {
                                              Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminOrdersScreen()));
                                            },
                                            child: Text('View All', style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold))
                                        ),
                                      ],
                                    ),
                                    const Divider(),
                                    orders.isEmpty
                                        ? const Padding(padding: EdgeInsets.all(32.0), child: Center(child: Text('No orders yet.', style: TextStyle(color: Colors.grey))))
                                        : ListView.builder(
                                      shrinkWrap: true,
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: orders.length > 5 ? 5 : orders.length,
                                      itemBuilder: (context, index) {

                                        final orderDoc = orders[orders.length - 1 - index];
                                        final order = orderDoc.data() as Map<String, dynamic>;

                                        String status = order['status'] ?? 'Pending';
                                        Color statusColor = status == 'Delivered' ? Colors.green : (status == 'Processing' ? Colors.blue : Colors.orange);

                                        // 🔴 අලුත්: පරණ Date ෆෝමැට් එකක් තිබ්බොත් Crash නොවෙන්න හැදුවා
                                        String dateStr = 'N/A';
                                        if (order['orderDate'] != null) {
                                          if (order['orderDate'] is Timestamp) {
                                            dateStr = DateFormat('MMM dd, hh:mm a').format((order['orderDate'] as Timestamp).toDate());
                                          } else {
                                            dateStr = order['orderDate'].toString();
                                          }
                                        }

                                        double orderTotal = 0;
                                        if (order['totalAmount'] != null) {
                                          orderTotal = double.tryParse(order['totalAmount'].toString()) ?? 0.0;
                                        }

                                        return ListTile(
                                          contentPadding: EdgeInsets.zero,
                                          leading: CircleAvatar(backgroundColor: statusColor.withOpacity(0.2), child: Icon(Icons.receipt_rounded, color: statusColor, size: 20)),
                                          title: Text(order['customerName'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold)),
                                          subtitle: Text(dateStr, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                          trailing: Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(currencyFormat.format(orderTotal), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                                              const SizedBox(height: 4),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                                                child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
                                              )
                                            ],
                                          ),
                                        );
                                      },
                                    )
                                  ],
                                ),
                              )
                            ],
                          );
                        }
                    );
                  }
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: Colors.grey.shade600, fontWeight: FontWeight.bold, fontSize: 14)),
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 20)),
            ],
          ),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, bool isSelected, VoidCallback onTap, {bool isRed = false}) {
    final color = isRed ? Colors.red : (isSelected ? darkGreen : Colors.black87);
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(title, style: TextStyle(color: color, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      tileColor: isSelected ? primaryGold.withOpacity(0.2) : Colors.transparent,
      onTap: onTap,
    );
  }
}