// lib/features/orders/presentation/screens/order_management_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // Date එක ලස්සනට පෙන්වන්න

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  String _filterStatus = 'All'; // All, Pending, Processing, Delivered, Cancelled

  final List<String> _statuses = ['Pending', 'Processing', 'Delivered', 'Cancelled'];

  // 🔴 Order Status එක වෙනස් කිරීම
  Future<void> _updateOrderStatus(String docId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('orders').doc(docId).update({
        'status': newStatus,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Order Status Updated to $newStatus ✅'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating status: $e'), backgroundColor: Colors.redAccent),
        );
      }
    }
  }

  // 🔴 ඕඩර් එකේ විස්තර බලන ලස්සන Popup එක
  void _showOrderDetails(Map<String, dynamic> order, String docId, bool isDark, Color gold) {
    final items = List<Map<String, dynamic>>.from(order['items'] ?? []);
    final double total = (order['totalAmount'] ?? 0).toDouble();
    final String customerName = order['customerName'] ?? 'Unknown Customer';
    final String address = order['address'] ?? 'No Address';
    final String phone = order['phone'] ?? 'No Phone';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Order Details', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
            IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
          ],
        ),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Customer Info
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: gold.withAlpha(20), borderRadius: BorderRadius.circular(12), border: Border.all(color: gold.withAlpha(50))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [const Icon(Icons.person, size: 16, color: Colors.grey), const SizedBox(width: 8), Text(customerName, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87))]),
                      const SizedBox(height: 8),
                      Row(children: [const Icon(Icons.phone, size: 16, color: Colors.grey), const SizedBox(width: 8), Text(phone, style: TextStyle(color: isDark ? Colors.white70 : Colors.black87))]),
                      const SizedBox(height: 8),
                      Row(children: [const Icon(Icons.location_on, size: 16, color: Colors.grey), const SizedBox(width: 8), Expanded(child: Text(address, style: TextStyle(color: isDark ? Colors.white70 : Colors.black87)))]),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Ordered Items
                Text('Items Ordered:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: isDark ? Colors.white70 : Colors.black87)),
                const SizedBox(height: 8),
                ...items.map((item) {
                  double itemTotal = (item['price'] * item['qty']).toDouble();
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(item['image'] ?? '', width: 50, height: 50, fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(width: 50, height: 50, color: Colors.grey.shade200, child: const Icon(Icons.image, color: Colors.grey))),
                    ),
                    title: Text(item['name'] ?? '', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    subtitle: Text('Qty: ${item['qty']} x Rs. ${item['price']}', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    trailing: Text(itemTotal > 0 ? 'Rs. $itemTotal' : 'TBC', style: TextStyle(fontWeight: FontWeight.bold, color: gold, fontSize: 16)),
                  );
                }),

                const Padding(padding: EdgeInsets.symmetric(vertical: 16.0), child: Divider()),

                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total Amount:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text(total > 0 ? 'Rs. $total' : 'To be confirmed', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: gold)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Order Management 🛒', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text('Manage and track customer web orders in real-time.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),

                // Filter Dropdown
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(8), border: Border.all(color: primaryGold.withAlpha(50))),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _filterStatus,
                      dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                      style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
                      icon: Icon(Icons.filter_list_rounded, color: primaryGold),
                      items: ['All', 'Pending', 'Processing', 'Delivered', 'Cancelled']
                          .map((status) => DropdownMenuItem(value: status, child: Text(status)))
                          .toList(),
                      onChanged: (val) {
                        setState(() => _filterStatus = val!);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Live Orders List
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF141414) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
                ),
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance.collection('orders').orderBy('orderDate', descending: true).snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No orders found yet. 📦', style: TextStyle(color: Colors.grey, fontSize: 16)));

                    final allOrders = snapshot.data!.docs;

                    // Filter Orders
                    final displayOrders = _filterStatus == 'All'
                        ? allOrders
                        : allOrders.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == _filterStatus).toList();

                    if (displayOrders.isEmpty) {
                      return Center(child: Text('No $_filterStatus orders found.', style: const TextStyle(color: Colors.grey, fontSize: 16)));
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: displayOrders.length,
                      separatorBuilder: (context, index) => Divider(color: isDark ? Colors.white10 : Colors.black12),
                      itemBuilder: (context, index) {
                        final doc = displayOrders[index];
                        final order = doc.data() as Map<String, dynamic>;

                        final String customerName = order['customerName'] ?? 'Unknown';
                        final double total = (order['totalAmount'] ?? 0).toDouble();
                        final String status = order['status'] ?? 'Pending';
                        final List items = order['items'] ?? [];

                        // Date Formatting (Using fallback if timestamp is missing)
                        String orderDate = 'Just Now';
                        if (order['orderDate'] != null) {
                          DateTime date = (order['orderDate'] as Timestamp).toDate();
                          orderDate = DateFormat('MMM dd, yyyy - hh:mm a').format(date);
                        }

                        // Status Colors
                        Color statusColor = Colors.grey;
                        if (status == 'Pending') statusColor = Colors.orangeAccent;
                        if (status == 'Processing') statusColor = Colors.blueAccent;
                        if (status == 'Delivered') statusColor = Colors.green;
                        if (status == 'Cancelled') statusColor = Colors.redAccent;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                          leading: CircleAvatar(
                            backgroundColor: statusColor.withAlpha(20),
                            radius: 25,
                            child: Icon(Icons.shopping_bag_rounded, color: statusColor),
                          ),
                          title: Text('$customerName  •  $orderDate', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 14)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text('${items.length} Items | Total: ${total > 0 ? 'Rs. $total' : 'TBC'}', style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontWeight: FontWeight.w600)),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // 🔴 Status Change Dropdown
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                decoration: BoxDecoration(color: statusColor.withAlpha(20), borderRadius: BorderRadius.circular(20), border: Border.all(color: statusColor.withAlpha(50))),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: status,
                                    dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                                    style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 13),
                                    icon: Icon(Icons.arrow_drop_down, color: statusColor),
                                    items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                                    onChanged: (newStatus) {
                                      if (newStatus != null && newStatus != status) {
                                        _updateOrderStatus(doc.id, newStatus);
                                      }
                                    },
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              // 🔴 View Details Button
                              ElevatedButton.icon(
                                style: ElevatedButton.styleFrom(backgroundColor: isDark ? Colors.white10 : Colors.grey.shade200, foregroundColor: isDark ? Colors.white : Colors.black87, elevation: 0),
                                onPressed: () => _showOrderDetails(order, doc.id, isDark, primaryGold),
                                icon: const Icon(Icons.visibility_rounded, size: 18),
                                label: const Text('View'),
                              )
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}