// lib/features/pos/presentation/screens/barcode_pos_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart'; // දවස සහ වෙලාව පෙන්වීමට (තිබුණේ නැත්නම් අවුලක් නෑ, පල්ලෙහා කෝඩ් එක වැඩ)

class BarcodePosScreen extends StatefulWidget {
  const BarcodePosScreen({super.key});

  @override
  State<BarcodePosScreen> createState() => _BarcodePosScreenState();
}

class _BarcodePosScreenState extends State<BarcodePosScreen> {
  final List<Map<String, dynamic>> _cart = [];
  bool _isProcessing = false;

  // බඩු කරත්තයට (Cart) එකතු කිරීම
  void _addToCart(Map<String, dynamic> product) {
    setState(() {
      int index = _cart.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        _cart[index]['qty']++;
      } else {
        _cart.add({...product, 'qty': 1});
      }
    });
  }

  // බිල ගෙවා අවසන් කිරීම (Checkout & Print)
  Future<void> _processCheckout() async {
    if (_cart.isEmpty) return;
    setState(() => _isProcessing = true);

    double totalAmount = _cart.fold(0, (sum, item) => sum + ((item['price'] as double) * (item['qty'] as int)));

    // 🔴 Auto Receipt Number Generator (ඔටෝ බිල් අංකයක් හැදීම)
    // උදාහරණයක් ලෙස: INV-67894 (මිලි තත්පර වලින් අංකයක් ගෙන එය අගින් කපා ගනී)
    String receiptNo = 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';

    // Offline/Stall සේල් එකක් විදිහට සේව් කිරීම (Status: Delivered)
    await FirebaseFirestore.instance.collection('orders').add({
      'customerName': 'Walk-in Customer (Stall/BMICH)',
      'phone': 'N/A',
      'address': 'Direct POS Sale',
      'items': _cart,
      'totalAmount': totalAmount,
      'status': 'Delivered',
      'paymentMethod': 'Cash (POS)',
      'receiptNumber': receiptNo, // 🔴 බිල් අංකය සේව් කිරීම
      'orderDate': FieldValue.serverTimestamp(),
    });

    setState(() {
      _cart.clear();
      _isProcessing = false;
    });

    if (mounted) {
      _showReceiptDialog(totalAmount, receiptNo); // බිල් අංකය බිල්පතට යැවීම
    }
  }

  // 🔴 බිල් පත (Receipt) පෙන්වීම
  void _showReceiptDialog(double total, String receiptNo) {
    // අද දවස සහ වෙලාව
    String formattedDate = "${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-${DateTime.now().day.toString().padLeft(2, '0')} ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Center(child: Text('ZINGA PRODUCTS', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 2))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('BMICH Exhibition Stall', style: TextStyle(color: Colors.black54)),
            const SizedBox(height: 8),
            const Text('Invoice / Receipt', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            // 🔴 බිල් අංකය සහ වෙලාව පෙන්වීම
            Text('Receipt No: $receiptNo', style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 13)),
            Text('Date: $formattedDate', style: const TextStyle(color: Colors.grey, fontSize: 11)),
            const Divider(thickness: 2),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('Item', style: TextStyle(fontWeight: FontWeight.bold)), Text('Total', style: TextStyle(fontWeight: FontWeight.bold))],
            ),
            const SizedBox(height: 8),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('GRAND TOTAL:', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                Text('Rs. $total', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Thank You for shopping with us!', style: TextStyle(fontStyle: FontStyle.italic)),
            const Text('100% Natural & Organic', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: Colors.grey))),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Printing Bill... 🖨️'), backgroundColor: Colors.green));
            },
            icon: const Icon(Icons.print_rounded, color: Colors.white),
            label: const Text('Print Bill', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFD4AF37)),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final isMobile = MediaQuery.of(context).size.width < 900;

    double cartTotal = _cart.fold(0, (sum, item) => sum + ((item['price'] as double) * (item['qty'] as int)));

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // වම් පැත්ත: බඩු ලිස්ට් එක (Products Grid)
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Point of Sale (POS) 🖨️', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                  Text('Quick billing for Trade Fairs & Pop-up Stalls.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  const SizedBox(height: 24),

                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('products').snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No products available.'));

                        final products = snapshot.data!.docs;

                        return GridView.builder(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: isMobile ? 2 : 4,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: products.length,
                          itemBuilder: (context, index) {
                            final doc = products[index];
                            final prod = doc.data() as Map<String, dynamic>;

                            double productPrice = double.tryParse(prod['price'].toString()) ?? 0.0;

                            return InkWell(
                              onTap: () => _addToCart({
                                'id': doc.id,
                                'name': prod['name'] ?? 'Product',
                                'price': productPrice,
                              }),
                              borderRadius: BorderRadius.circular(12),
                              child: Card(
                                color: isDark ? const Color(0xFF141414) : Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(prod['image'] ?? '', height: 60, width: 60, fit: BoxFit.cover, errorBuilder: (c,e,s) => const Icon(Icons.image))),
                                      const SizedBox(height: 12),
                                      Text(prod['name'] ?? '', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isDark ? Colors.white : Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
                                      const SizedBox(height: 8),
                                      Text('Rs. $productPrice', style: TextStyle(color: primaryGold, fontWeight: FontWeight.w900)),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            if (!isMobile) const SizedBox(width: 24),

            // දකුණු පැත්ත: බිල්පත (Cart / Invoice)
            if (!isMobile)
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Current Bill', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                      const Divider(),
                      Expanded(
                        child: _cart.isEmpty
                            ? const Center(child: Text('No items added', style: TextStyle(color: Colors.grey)))
                            : ListView.builder(
                          itemCount: _cart.length,
                          itemBuilder: (context, index) {
                            final item = _cart[index];
                            double itemPrice = item['price'];
                            int itemQty = item['qty'];
                            double itemTotal = itemPrice * itemQty;

                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(item['name'], style: TextStyle(fontSize: 13, color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                              subtitle: Text('Rs. $itemPrice x $itemQty = Rs. $itemTotal', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                              trailing: IconButton(
                                icon: const Icon(Icons.remove_circle, color: Colors.redAccent),
                                onPressed: () {
                                  setState(() {
                                    if (itemQty > 1) {
                                      _cart[index]['qty']--;
                                    } else {
                                      _cart.removeAt(index);
                                    }
                                  });
                                },
                              ),
                            );
                          },
                        ),
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white54 : Colors.black54)),
                          Text('Rs. $cartTotal', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: primaryGold)),
                        ],
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isProcessing || _cart.isEmpty ? null : _processCheckout,
                          icon: _isProcessing ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.receipt_long_rounded, color: Colors.white),
                          label: const Text('Checkout & Print', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green, padding: const EdgeInsets.symmetric(vertical: 20), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
                        ),
                      )
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}