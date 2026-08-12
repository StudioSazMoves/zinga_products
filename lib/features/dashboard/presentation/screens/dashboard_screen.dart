// lib/features/dashboard/presentation/screens/dashboard_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkGreen = const Color(0xFF0F3E21);
  final int lowStockThreshold = 10; // 🔴 මේ ගාණට වඩා අඩු වුණොත් Low Stock Alert වෙනවා

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isMobile = MediaQuery.of(context).size.width < 900;
    final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Dashboard & Stock Analytics 📊',
                      style: TextStyle(
                        fontSize: isMobile ? 22 : 28,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Real-time inventory health, low-stock warnings & business metrics.',
                      style: TextStyle(color: isDark ? Colors.white54 : Colors.black54, fontSize: 13),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: primaryGold.withAlpha(30),
                    border: Border.all(color: primaryGold),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.shield_outlined, color: primaryGold, size: 18),
                      const SizedBox(width: 8),
                      Text('AI Stock Sentinel Active', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                )
              ],
            ),
            const SizedBox(height: 28),

            // 🔴 Firebase Stream එකෙන් Real-time Live Metrics & Alerts ගණනය කිරීම
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance.collection('products').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator(color: primaryGold));
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No products data available for analytics.'));
                }

                final products = snapshot.data!.docs;

                int totalProducts = products.length;
                int lowStockCount = 0;
                int outOfStockCount = 0;
                double totalInventoryValue = 0.0;
                List<Map<String, dynamic>> lowStockList = [];

                for (var doc in products) {
                  final data = doc.data() as Map<String, dynamic>;
                  int stock = int.tryParse(data['stock']?.toString() ?? data['qty']?.toString() ?? '0') ?? 0;
                  double price = double.tryParse(data['price']?.toString() ?? '0.0') ?? 0.0;

                  totalInventoryValue += (stock * price);

                  if (stock <= 0) {
                    outOfStockCount++;
                    lowStockList.add({...data, 'id': doc.id, 'stock': stock, 'status': 'OUT_OF_STOCK'});
                  } else if (stock <= lowStockThreshold) {
                    lowStockCount++;
                    lowStockList.add({...data, 'id': doc.id, 'stock': stock, 'status': 'LOW_STOCK'});
                  }
                }

                int healthyStockCount = totalProducts - (lowStockCount + outOfStockCount);
                double healthPercentage = totalProducts > 0 ? (healthyStockCount / totalProducts) : 1.0;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. KPI Analytics Overview Cards
                    LayoutBuilder(
                      builder: (context, constraints) {
                        int crossAxisCount = isMobile ? 2 : 4;
                        return GridView.count(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisCount: crossAxisCount,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: isMobile ? 1.3 : 1.6,
                          children: [
                            _buildKpiCard('Total Products', '$totalProducts Items', Icons.inventory_2_rounded, Colors.blueAccent, isDark),
                            _buildKpiCard('Inventory Value', currencyFormat.format(totalInventoryValue), Icons.account_balance_wallet_rounded, primaryGold, isDark),
                            _buildKpiCard('Low Stock Items', '$lowStockCount Items', Icons.warning_amber_rounded, Colors.orangeAccent, isDark, isWarning: lowStockCount > 0),
                            _buildKpiCard('Out of Stock', '$outOfStockCount Items', Icons.remove_shopping_cart_rounded, Colors.redAccent, isDark, isDanger: outOfStockCount > 0),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 28),

                    // 2. Stock Health Index Bar
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF141414) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Inventory Health Index', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                              Text('${(healthPercentage * 100).toStringAsFixed(1)}% Healthy', style: TextStyle(fontWeight: FontWeight.bold, color: healthPercentage > 0.7 ? Colors.green : Colors.orange)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: healthPercentage,
                              minHeight: 12,
                              backgroundColor: Colors.redAccent.withAlpha(50),
                              valueColor: AlwaysStoppedAnimation<Color>(
                                healthPercentage > 0.7 ? Colors.green : (healthPercentage > 0.4 ? Colors.orangeAccent : Colors.redAccent),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildLegendItem('Healthy ($healthyStockCount)', Colors.green, isDark),
                              _buildLegendItem('Low Stock ($lowStockCount)', Colors.orangeAccent, isDark),
                              _buildLegendItem('Out of Stock ($outOfStockCount)', Colors.redAccent, isDark),
                            ],
                          )
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),

                    // 🔴 3. SMART LOW-STOCK ALERTS & WARNING ZONE
                    Row(
                      children: [
                        const Icon(Icons.notifications_active_rounded, color: Colors.redAccent, size: 28),
                        const SizedBox(width: 10),
                        Text(
                          'Smart Low-Stock Alerts (${lowStockList.length})',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    if (lowStockList.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(32),
                        decoration: BoxDecoration(
                          color: Colors.green.withAlpha(20),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.green.withAlpha(100)),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.check_circle_rounded, color: Colors.green, size: 50),
                            SizedBox(height: 12),
                            Text('All stock levels are healthy! 🎉', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.green)),
                            Text('No items are below the threshold of 10 units.', style: TextStyle(color: Colors.grey)),
                          ],
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: lowStockList.length,
                        itemBuilder: (context, index) {
                          final item = lowStockList[index];
                          bool isZero = item['status'] == 'OUT_OF_STOCK';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: isZero ? Colors.red.withAlpha(15) : Colors.orange.withAlpha(15),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isZero ? Colors.redAccent : Colors.orangeAccent),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Container(
                                    width: 50, height: 50,
                                    color: Colors.white,
                                    child: Image.network(
                                      item['image'] ?? '',
                                      fit: BoxFit.contain,
                                      errorBuilder: (c, e, s) => const Icon(Icons.image, color: Colors.grey),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['name'] ?? 'Product Item',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Category: ${item['category'] ?? 'General'}',
                                        style: TextStyle(fontSize: 12, color: isDark ? Colors.white54 : Colors.black54),
                                      ),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isZero ? Colors.redAccent : Colors.orangeAccent,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        isZero ? 'OUT OF STOCK (0)' : 'ONLY ${item['stock']} LEFT',
                                        style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    InkWell(
                                      onTap: () {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text('Opening procurement order for ${item['name']}... 📦'),
                                            backgroundColor: Colors.blueAccent,
                                          ),
                                        );
                                      },
                                      child: Row(
                                        children: [
                                          Icon(Icons.add_shopping_cart_rounded, size: 14, color: primaryGold),
                                          const SizedBox(width: 4),
                                          Text('Restock Order', style: TextStyle(color: primaryGold, fontWeight: FontWeight.bold, fontSize: 12)),
                                        ],
                                      ),
                                    )
                                  ],
                                )
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String title, String value, IconData icon, Color color, bool isDark, {bool isWarning = false, bool isDanger = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF141414) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDanger ? Colors.redAccent : (isWarning ? Colors.orangeAccent : (isDark ? Colors.white10 : Colors.black12)),
          width: isDanger || isWarning ? 2 : 1,
        ),
        boxShadow: isDanger || isWarning
            ? [BoxShadow(color: (isDanger ? Colors.redAccent : Colors.orangeAccent).withAlpha(40), blurRadius: 10)]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isDark ? Colors.white54 : Colors.black54)),
              Icon(icon, color: color, size: 22),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color, bool isDark) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: isDark ? Colors.white70 : Colors.black87, fontWeight: FontWeight.bold)),
      ],
    );
  }
}