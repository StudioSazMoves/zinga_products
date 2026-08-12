// lib/features/admin/presentation/screens/admin_analytics_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminAnalyticsScreen extends StatefulWidget {
  const AdminAnalyticsScreen({super.key});

  @override
  State<AdminAnalyticsScreen> createState() => _AdminAnalyticsScreenState();
}

class _AdminAnalyticsScreenState extends State<AdminAnalyticsScreen> {
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkGreen = const Color(0xFF0F3E21);
  final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: darkGreen,
        title: const Text('Business Analytics 📊', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No data for analytics yet.', style: TextStyle(color: Colors.grey)));

          final orders = snapshot.data!.docs;

          double totalRevenue = 0;
          double pendingRevenue = 0;
          int codOrders = 0;
          int bankOrders = 0;

          for (var doc in orders) {
            final data = doc.data() as Map<String, dynamic>;
            double amount = (data['totalAmount'] ?? 0).toDouble();

            if (data['status'] == 'Delivered') totalRevenue += amount;
            if (data['status'] == 'Pending' || data['status'] == 'Processing') pendingRevenue += amount;

            if (data['paymentMethod'] == 'COD') codOrders++;
            if (data['paymentMethod'] == 'Bank Transfer') bankOrders++;
          }

          double avgOrderValue = totalRevenue > 0 ? (totalRevenue / orders.length) : 0.0;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Revenue Card
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [darkGreen, const Color(0xFF1E5C3A)]),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [BoxShadow(color: darkGreen.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 10))],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Total Confirmed Revenue', style: TextStyle(color: Colors.white70, fontSize: 16)),
                          const SizedBox(height: 8),
                          Text(currencyFormat.format(totalRevenue), style: const TextStyle(color: Colors.white, fontSize: 36, fontWeight: FontWeight.w900)),
                        ],
                      ),
                      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.show_chart_rounded, color: Colors.white, size: 40))
                    ],
                  ),
                ),
                const SizedBox(height: 32),

                // Insights Grid
                GridView.count(
                  crossAxisCount: MediaQuery.of(context).size.width < 900 ? 2 : 4,
                  shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 1.5,
                  children: [
                    _buildInsightCard('Avg. Order Value', currencyFormat.format(avgOrderValue), Icons.shopping_cart_checkout_rounded, Colors.blue),
                    _buildInsightCard('Pending Revenue', currencyFormat.format(pendingRevenue), Icons.hourglass_top_rounded, Colors.orange),
                    _buildInsightCard('COD Orders', '$codOrders', Icons.local_shipping_rounded, Colors.purple),
                    _buildInsightCard('Bank Transfers', '$bankOrders', Icons.account_balance_rounded, Colors.teal),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInsightCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(children: [Icon(icon, color: color, size: 20), const SizedBox(width: 8), Expanded(child: Text(title, style: TextStyle(color: Colors.grey.shade600, fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis))]),
          const Spacer(),
          Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.black87)),
        ],
      ),
    );
  }
}