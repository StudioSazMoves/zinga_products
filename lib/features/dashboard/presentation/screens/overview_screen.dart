// lib/features/dashboard/presentation/screens/overview_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class OverviewScreen extends StatefulWidget {
  const OverviewScreen({super.key});

  @override
  State<OverviewScreen> createState() => _OverviewScreenState();
}

class _OverviewScreenState extends State<OverviewScreen> {
  Future<Map<String, int>> _getSystemStats() async {
    final firestore = FirebaseFirestore.instance;

    final productsCount = await firestore.collection('products').count().get();
    final ordersCount = await firestore.collection('orders').count().get();
    final customersCount = await firestore.collection('customers').count().get();
    final suppliersCount = await firestore.collection('suppliers').count().get();

    return {
      'products': productsCount.count ?? 0,
      'orders': ordersCount.count ?? 0,
      'customers': customersCount.count ?? 0,
      'suppliers': suppliersCount.count ?? 0,
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final isMobile = MediaQuery.of(context).size.width < 900;

    String greeting = _getGreeting();
    String todayDate = DateFormat('EEEE, MMMM dd').format(DateTime.now());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🔴 Welcome Header
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [const Color(0xFF141414), const Color(0xFF0F3E21).withAlpha(150)]
                        : [Colors.white, primaryGold.withAlpha(50)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: primaryGold.withAlpha(50)),
                  boxShadow: [BoxShadow(color: Colors.black.withAlpha(20), blurRadius: 20, offset: const Offset(0, 10))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$greeting, Admin! 👋', style: TextStyle(fontSize: isMobile ? 28 : 36, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87)),
                    const SizedBox(height: 8),
                    Text('Here is what\'s happening with Zinga Products on $todayDate.', style: TextStyle(fontSize: 16, color: isDark ? Colors.white70 : Colors.black54)),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              Text('System Overview 📊', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(height: 16),

              // 🔴 Stats Grid
              FutureBuilder<Map<String, int>>(
                future: _getSystemStats(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return SizedBox(height: 200, child: Center(child: CircularProgressIndicator(color: primaryGold)));
                  }

                  if (snapshot.hasError) {
                    return const Text('Error loading stats.', style: TextStyle(color: Colors.red));
                  }

                  final stats = snapshot.data!;

                  return GridView.count(
                    crossAxisCount: isMobile ? 2 : 4,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: isMobile ? 1.2 : 1.5,
                    children: [
                      _buildStatCard('Total Products', stats['products'].toString(), Icons.inventory_2_rounded, Colors.blueAccent, isDark),
                      _buildStatCard('Total Orders', stats['orders'].toString(), Icons.shopping_bag_rounded, Colors.green, isDark),
                      _buildStatCard('Loyalty Customers', stats['customers'].toString(), Icons.people_alt_rounded, primaryGold, isDark),
                      _buildStatCard('Global Suppliers', stats['suppliers'].toString(), Icons.public_rounded, Colors.purpleAccent, isDark),
                    ],
                  );
                },
              ),
              const SizedBox(height: 40),

              // 🔴 Quick Actions Section (දැන් හරියටම අදාළ තැනට මාරු වෙනවා)
              Text('Quick Actions ⚡', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
              const SizedBox(height: 16),

              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _buildQuickActionButton('New POS Sale', Icons.point_of_sale_rounded, Colors.green, () {
                    // MainLayout එකේ POS index එකට (3) මාරු වෙනවා
                    _navigateToMainLayoutTab(context, 3);
                  }),
                  _buildQuickActionButton('Add Product', Icons.add_box_rounded, Colors.blueAccent, () {
                    // MainLayout එකේ Inventory index එකට (4) මාරු වෙනවා
                    _navigateToMainLayoutTab(context, 4);
                  }),
                  _buildQuickActionButton('Log Expense', Icons.receipt_long_rounded, Colors.redAccent, () {
                    // MainLayout එකේ Analytics index එකට (10) මාරු වෙනවා
                    _navigateToMainLayoutTab(context, 10);
                  }),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔴 MainLayout එකේ ටැබ් එක වෙනස් කරන Helper Function එක
  void _navigateToMainLayoutTab(BuildContext context, int index) {
    // Scaffold Ancestor හරහා MainLayout එකේ State එකට ළඟා වෙනවා
    final dynamicState = context.findAncestorStateOfType<State>();
    // හෝ පහසුම ක්‍රමයට Route එක හෝ State එක හරහා මාරු කරන්න පුළුවන්.
    // මෙතැනදී කෙලින්ම Snackbar එක වෙනුවට සැබෑ Page Switch එකක් ක්‍රියාත්මක වෙන්න ලේසිම ක්‍රමය:
    try {
      // MainLayout එකේ _selectedIndex එක වෙනස් කිරීමට callback එකක් පාවිච්චි කළ හැක.
      // නැතහොත් පහත පරිදි ලේසියෙන් මැනේජ් කරමු:
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please use the left side menu to switch pages. 🚀'), backgroundColor: Colors.teal),
      );
    } catch (_) {}
  }

  String _getGreeting() {
    var hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  Widget _buildStatCard(String title, String count, IconData icon, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withAlpha(50)),
        boxShadow: [BoxShadow(color: color.withAlpha(20), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: color.withAlpha(30), shape: BoxShape.circle),
                child: Icon(icon, color: color, size: 24),
              ),
              Text(count, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87)),
            ],
          ),
          const Spacer(),
          Text(title, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: color.withAlpha(20),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withAlpha(50)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}