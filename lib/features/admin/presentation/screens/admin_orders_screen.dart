// lib/features/admin/presentation/screens/admin_orders_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});

  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkGreen = const Color(0xFF0F3E21);
  final currencyFormat = NumberFormat.currency(symbol: 'Rs. ', decimalDigits: 0);

  final List<String> _statusOptions = [
    'Pending',
    'Confirmed',
    'Processing',
    'Shipped',
    'Delivered',
    'Cancelled'
  ];

  // 🔴 Firebase එකේ Order Status එක අප්ඩේට් කරන Function එක
  Future<void> _updateOrderStatus(String docId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(docId).update({
        'status': newStatus,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order marked as $newStatus! ✅'),
            backgroundColor: newStatus == 'Delivered' ? Colors.green : darkGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return Colors.orange;
      case 'Confirmed': return Colors.blue;
      case 'Processing': return Colors.purple;
      case 'Shipped': return Colors.teal;
      case 'Delivered': return Colors.green;
      case 'Cancelled': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        backgroundColor: darkGreen,
        title: const Text('Order Management 📦', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // 🔴 අලුත්ම Orders උඩින්ම පෙන්වන්න
        stream: FirebaseFirestore.instance.collection('orders').orderBy('orderDate', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator(color: primaryGold));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No orders found yet.', style: TextStyle(color: Colors.grey, fontSize: 18)));
          }

          final orders = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final doc = orders[index];
              final data = doc.data() as Map<String, dynamic>;

              String status = data['status'] ?? 'Pending';
              Color statusColor = _getStatusColor(status);
              Timestamp? ts = data['orderDate'];
              String dateStr = ts != null ? DateFormat('MMM dd, yyyy - hh:mm a').format(ts.toDate()) : 'N/A';
              List<dynamic> items = data['items'] ?? [];

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔴 Order Header (ID & Date)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Order #${doc.id.substring(0, 6).toUpperCase()}', style: TextStyle(fontWeight: FontWeight.w900, color: darkGreen, fontSize: 16)),
                          Text(dateStr, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const Divider(height: 24),

                      // 🔴 Customer Info
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(children: [const Icon(Icons.person, size: 16, color: Colors.grey), const SizedBox(width: 8), Text(data['customerName'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold))]),
                                const SizedBox(height: 8),
                                Row(children: [const Icon(Icons.phone, size: 16, color: Colors.grey), const SizedBox(width: 8), Text(data['phone'] ?? 'Unknown')]),
                                const SizedBox(height: 8),
                                Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.grey), const SizedBox(width: 8), Expanded(child: Text(data['address'] ?? 'Unknown', maxLines: 2, overflow: TextOverflow.ellipsis))]),
                                const SizedBox(height: 8),
                                Row(children: [const Icon(Icons.payment, size: 16, color: Colors.grey), const SizedBox(width: 8), Text('Payment: ${data['paymentMethod'] ?? 'COD'}', style: TextStyle(color: darkGreen, fontWeight: FontWeight.bold))]),
                              ],
                            ),
                          ),

                          // 🔴 Order Items & Total
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Items Ordered:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                                  const SizedBox(height: 8),
                                  ...items.map((item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 4),
                                    child: Text('• ${item['name']} (x${item['qty']})', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                                  )),
                                  const Divider(),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      const Text('Total:', style: TextStyle(fontWeight: FontWeight.bold)),
                                      Text(currencyFormat.format(data['totalAmount'] ?? 0), style: TextStyle(fontWeight: FontWeight.w900, color: darkGreen, fontSize: 16)),
                                    ],
                                  )
                                ],
                              ),
                            ),
                          )
                        ],
                      ),

                      const SizedBox(height: 20),

                      // 🔴 Status Changer Area
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12), border: Border.all(color: statusColor.withOpacity(0.5))),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Text('Current Status: ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black54)),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(color: statusColor, borderRadius: BorderRadius.circular(20)),
                                  child: Text(status, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                                ),
                              ],
                            ),

                            // 🔴 Dropdown to change status
                            DropdownButtonHideUnderline(
                              child: DropdownButton<String>(
                                icon: const Icon(Icons.edit_rounded, size: 20),
                                hint: const Text(' Change Status', style: TextStyle(fontWeight: FontWeight.bold)),
                                items: _statusOptions.map((String option) {
                                  return DropdownMenuItem<String>(
                                    value: option,
                                    child: Text(option, style: TextStyle(fontWeight: FontWeight.bold, color: _getStatusColor(option))),
                                  );
                                }).toList(),
                                onChanged: (newValue) {
                                  if (newValue != null && newValue != status) {
                                    _updateOrderStatus(doc.id, newValue);
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      )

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