// lib/main_layout.dart

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 🔴 අලුත්: Role එක බලන්න
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/theme_provider.dart';
import 'core/offline/offline_sync_screen.dart';
import 'features/dashboard/presentation/screens/overview_screen.dart';
import 'features/dashboard/presentation/screens/dashboard_screen.dart';
import 'features/orders/presentation/screens/order_management_screen.dart';
import 'features/pos/presentation/screens/pos_billing_screen.dart';
import 'features/inventory/presentation/screens/inventory_management_screen.dart';
import 'features/manufacturing/presentation/screens/manufacturing_screen.dart';
import 'features/suppliers/presentation/screens/supplier_screen.dart';
import 'features/suppliers/presentation/screens/suppliers_screen.dart';
import 'features/procurement/presentation/screens/procurement_management_screen.dart';
import 'features/loyalty/presentation/screens/loyalty_management_screen.dart';
import 'features/hr/presentation/screens/hr_management_screen.dart';
import 'features/analytics/presentation/screens/analytics_screen.dart';
import 'features/media/presentation/screens/media_hub_screen.dart';
import 'core/offline/presentation/screens/sync_screen.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;
  bool _isLoadingRole = true; // Role එක ලෝඩ් වෙනකන් පෙන්නන්න

  // 🔴 අලුත්: User ගේ විස්තර සහ Role එක තියාගන්න Variables
  String _userRole = 'Cashier'; // Default Role
  String _userName = 'Staff Member';

  final List<String> _pageTitles = [
    'System Overview', 'Admin Dashboard', 'Order Management', 'POS Billing',
    'Inventory Management', 'Manufacturing', 'Suppliers', 'Procurement',
    'Loyalty Program', 'HR & Payroll', 'Analytics & Reports', 'Media Hub', 'Sync & Queue'
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserRole(); // 🔴 ඇප් එක ඕපන් වෙද්දිම Role එක හොයනවා
  }

  // 🔴 Firebase එකෙන් ලොග් වෙලා ඉන්න කෙනාගේ Role එක හොයන සුපිරි Function එක
  Future<void> _fetchUserRole() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        // Firestore එකේ 'staff' කියන Collection එකෙන් අදාළ කෙනාගේ විස්තර ගන්නවා
        DocumentSnapshot doc = await FirebaseFirestore.instance.collection('staff').doc(user.uid).get();

        if (doc.exists) {
          setState(() {
            _userRole = doc['role'] ?? 'Cashier';
            _userName = doc['name'] ?? 'Staff Member';
          });
        } else {
          // 🔴 ඔයාගේ Email එක නම් ඔටෝම 'Super Admin' දෙනවා! (Backup එකක් විදිහට)
          if (user.email == 'admin@zingaproducts.com') { // ඔයාගේ ඇඩ්මින් ඊමේල් එක මෙතනට දෙන්න
            setState(() {
              _userRole = 'Super Admin';
              _userName = 'Main Admin';
            });
          }
        }
      } catch (e) {
        print("Error fetching role: $e");
      }
    }

    // Cashier කෙනෙක් නම්, එයාට Overview (0) පේන්නේ නැති නිසා ඔටෝම POS (3) එකට යවනවා
    setState(() {
      if (_userRole == 'Cashier') {
        _selectedIndex = 3;
      } else {
        _selectedIndex = 0;
      }
      _isLoadingRole = false;
    });
  }

  // 🔴 Role එක අනුව access තියෙනවද කියලා බලන Function එක
  bool _hasAccess(List<String> allowedRoles) {
    return allowedRoles.contains(_userRole);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingRole) {
      return const Scaffold(
        backgroundColor: Color(0xFF0F2027),
        body: Center(child: CircularProgressIndicator(color: Color(0xFFD4AF37))),
      );
    }

    final List<Widget> screens = [
      const OverviewScreen(),               // 0
      const DashboardScreen(),              // 1
      const OrderManagementScreen(),        // 2
      const PosBillingScreen(),             // 3
      const InventoryManagementScreen(),    // 4
      const ManufacturingScreen(),          // 5
      const SuppliersScreen(),              // 6
      const ProcurementManagementScreen(),  // 7
      const LoyaltyManagementScreen(),      // 8
      const HrManagementScreen(),           // 9
      const AnalyticsScreen(),              // 10
      const MediaHubScreen(),               // 11
      const SyncScreen(),                   // 12
    ];

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Row(
        children: [
          // 🔴 වම් පැත්තේ මෙනු එක (Role එක අනුව වෙනස් වෙනවා!)
          Container(
            width: 250,
            color: const Color(0xFF0F2027),
            child: Column(
              children: [
                const SizedBox(height: 30),
                Container(
                  width: 85, height: 85,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    shape: BoxShape.circle,
                    border: Border.all(color: const Color(0xFFD4AF37), width: 2),
                    boxShadow: [BoxShadow(color: const Color(0xFFD4AF37).withAlpha(100), blurRadius: 15)],
                  ),
                  child: ClipOval(
                    child: Image.network(
                      'https://res.cloudinary.com/dbusjlwse/image/upload/v1786209593/un6igzhmoydrvnn1lsyt.png',
                      fit: BoxFit.cover,
                      errorBuilder: (c, e, s) => const Icon(Icons.spa, color: Colors.green, size: 40),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text('ZINGA ERP', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2)),
                const SizedBox(height: 4),
                // 🔴 Role එක ලෝගෝ එකට යටින් පෙන්වනවා
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: _userRole == 'Super Admin' ? const Color(0xFFD4AF37) : Colors.blueGrey, borderRadius: BorderRadius.circular(20)),
                  child: Text(_userRole.toUpperCase(), style: const TextStyle(color: Colors.black, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                ),
                const SizedBox(height: 16),
                const Divider(color: Colors.white24, thickness: 1),

                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    children: [
                      // 🔴 MAIN (Admin, Manager)
                      if (_hasAccess(['Super Admin', 'Manager'])) ...[
                        _buildMenuCategory('MAIN'),
                        _buildMenuItem(0, 'Overview', Icons.home_rounded),
                        _buildMenuItem(1, 'Dashboard', Icons.dashboard_rounded),
                      ],

                      // 🔴 SALES & BILLING (Admin, Manager, Cashier)
                      if (_hasAccess(['Super Admin', 'Manager', 'Cashier'])) ...[
                        _buildMenuCategory('SALES & BILLING'),
                        if (_hasAccess(['Super Admin', 'Manager']))
                          _buildMenuItem(2, 'Orders', Icons.shopping_cart_checkout_rounded),

                        _buildMenuItem(3, 'POS Billing', Icons.point_of_sale_rounded),
                        _buildMenuItem(8, 'Loyalty', Icons.stars_rounded),
                      ],

                      // 🔴 STOCK & PRODUCTION (Admin, Manager)
                      if (_hasAccess(['Super Admin', 'Manager'])) ...[
                        _buildMenuCategory('STOCK & PRODUCTION'),
                        _buildMenuItem(4, 'Inventory', Icons.inventory_2_rounded),
                        _buildMenuItem(5, 'Manufacturing', Icons.precision_manufacturing_rounded),
                        _buildMenuItem(7, 'Procure', Icons.local_shipping_rounded),
                        _buildMenuItem(6, 'Suppliers', Icons.domain_rounded),
                      ],

                      // 🔴 MANAGEMENT (Super Admin Only!)
                      if (_hasAccess(['Super Admin'])) ...[
                        _buildMenuCategory('MANAGEMENT'),
                        _buildMenuItem(9, 'HR & Pay', Icons.people_alt_rounded),
                        _buildMenuItem(10, 'Analytics', Icons.analytics_rounded),
                        _buildMenuItem(11, 'Media Hub', Icons.perm_media_rounded),
                      ],

                      // 🔴 SYSTEM (Admin, Manager)
                      if (_hasAccess(['Super Admin', 'Manager'])) ...[
                        _buildMenuCategory('SYSTEM'),
                        _buildMenuItem(12, 'Sync & Queue', Icons.cloud_sync_rounded),
                      ],
                    ],
                  ),
                ),

                const Divider(color: Colors.white24, thickness: 1),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    onPressed: () async => await FirebaseAuth.instance.signOut(),
                    icon: const Icon(Icons.logout, color: Colors.white),
                    label: const Text('LOGOUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // දකුණු පැත්තේ පෙන්වන අදාළ පිටුව
          Expanded(
            child: Container(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: Column(
                children: [
                  // Top App Bar
                  Container(
                    height: 80,
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF141414) : Colors.white,
                      boxShadow: [BoxShadow(color: Colors.black.withAlpha(isDark ? 50 : 10), blurRadius: 10, offset: const Offset(0, 2))],
                    ),
                    child: Row(
                      children: [
                        Text(
                          _pageTitles[_selectedIndex],
                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87),
                        ),
                        const Spacer(),

                        Consumer(
                            builder: (context, ref, child) {
                              return InkWell(
                                onTap: () => ref.read(themeProvider.notifier).toggleTheme(),
                                borderRadius: BorderRadius.circular(30),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, shape: BoxShape.circle),
                                  child: Icon(
                                    isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                                    color: isDark ? const Color(0xFFD4AF37) : Colors.black54,
                                    size: 24,
                                  ),
                                ),
                              );
                            }
                        ),
                        const SizedBox(width: 20),

                        Stack(
                          alignment: Alignment.center,
                          children: [
                            InkWell(
                              onTap: () {},
                              borderRadius: BorderRadius.circular(30),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(color: isDark ? Colors.white10 : Colors.grey.shade100, shape: BoxShape.circle),
                                child: Icon(Icons.notifications_none_rounded, color: isDark ? Colors.white70 : Colors.black54, size: 24),
                              ),
                            ),
                            Positioned(
                              right: 2, top: 2,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle, border: Border.all(color: isDark ? const Color(0xFF141414) : Colors.white, width: 2)),
                                child: const Text('3', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                              ),
                            )
                          ],
                        ),
                        const SizedBox(width: 24),
                        Container(width: 1, height: 40, color: isDark ? Colors.white24 : Colors.grey.shade300),
                        const SizedBox(width: 24),

                        // 👤 🔴 Profile එකේ නමයි Role එකයි පෙන්නනවා
                        Row(
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text('Hello, $_userName', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                                Text(_userRole, style: TextStyle(fontSize: 12, color: _userRole == 'Super Admin' ? const Color(0xFFD4AF37) : Colors.green)),
                              ],
                            ),
                            const SizedBox(width: 12),
                            CircleAvatar(
                              radius: 20,
                              backgroundImage: NetworkImage('https://ui-avatars.com/api/?name=${_userName.replaceAll(' ', '+')}&background=0F3E21&color=fff&bold=true'),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),

                  // SCREEN CONTENT
                  Expanded(
                    child: screens[_selectedIndex],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCategory(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, top: 12, bottom: 6),
      child: Text(title, style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
    );
  }

  Widget _buildMenuItem(int index, String title, IconData icon) {
    final isSelected = _selectedIndex == index;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      child: InkWell(
        onTap: () => setState(() => _selectedIndex = index),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          decoration: BoxDecoration(color: isSelected ? const Color(0xFFD4AF37) : Colors.transparent, borderRadius: BorderRadius.circular(8)),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? Colors.black : Colors.white70, size: 20),
              const SizedBox(width: 16),
              Text(title, style: TextStyle(color: isSelected ? Colors.black : Colors.white70, fontSize: 13, fontWeight: isSelected ? FontWeight.bold : FontWeight.w500)),
            ],
          ),
        ),
      ),
    );
  }
}