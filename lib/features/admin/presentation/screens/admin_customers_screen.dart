// lib/features/admin/presentation/screens/admin_customers_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminCustomersScreen extends StatefulWidget {
  const AdminCustomersScreen({super.key});

  @override
  State<AdminCustomersScreen> createState() => _AdminCustomersScreenState();
}

class _AdminCustomersScreenState extends State<AdminCustomersScreen> {
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkGreen = const Color(0xFF0F3E21);
  final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: darkGreen,
        title: const Text('Customer Database 👥', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('orders').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No customers found yet.', style: TextStyle(color: Colors.grey)));

          final orders = snapshot.data!.docs;

          // 🔴 Orders වලින් Customers ලාව Group කරනවා (ෆෝන් නම්බර් එක අනුව)
          Map<String, Map<String, dynamic>> customerData = {};

          for (var doc in orders) {
            final data = doc.data() as Map<String, dynamic>;
            String phone = data['phone'] ?? 'Unknown';
            String name = data['customerName'] ?? 'Unknown';
            double amount = (data['totalAmount'] ?? 0).toDouble();

            if (customerData.containsKey(phone)) {
              customerData[phone]!['totalSpent'] += amount;
              customerData[phone]!['ordersCount'] += 1;
            } else {
              customerData[phone] = {
                'name': name,
                'phone': phone,
                'totalSpent': amount,
                'ordersCount': 1,
              };
            }
          }

          // වැඩිම සල්ලි වියදම් කරපු කස්ටමර්ස්ලව උඩට ගන්න Sort කරනවා
          List<Map<String, dynamic>> sortedCustomers = customerData.values.toList();
          sortedCustomers.sort((a, b) => b['totalSpent'].compareTo(a['totalSpent']));

          return ListView.builder(
            padding: const EdgeInsets.all(24),
            itemCount: sortedCustomers.length,
            itemBuilder: (context, index) {
              final cust = sortedCustomers[index];
              bool isTopCustomer = index < 3; // මුල් 3 දෙනාට විශේෂ පෙනුමක්!

              return Card(
                elevation: isTopCustomer ? 5 : 2,
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: isTopCustomer ? primaryGold.withOpacity(0.1) : Colors.white,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  leading: CircleAvatar(
                    backgroundColor: isTopCustomer ? primaryGold : darkGreen.withOpacity(0.1),
                    radius: 24,
                    child: isTopCustomer
                        ? const Icon(Icons.star_rounded, color: Colors.white)
                        : const Icon(Icons.person, color: Color(0xFF0F3E21)),
                  ),
                  title: Text(cust['name'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  subtitle: Text('📞 ${cust['phone']}\n📦 Total Orders: ${cust['ordersCount']}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Total Spent', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                      Text(currencyFormat.format(cust['totalSpent']), style: TextStyle(color: darkGreen, fontWeight: FontWeight.w900, fontSize: 16)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}