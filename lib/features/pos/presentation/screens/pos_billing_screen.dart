// lib/features/pos/presentation/screens/pos_billing_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'dart:typed_data';

class PosBillingScreen extends StatefulWidget {
  const PosBillingScreen({super.key});

  @override
  State<PosBillingScreen> createState() => _PosBillingScreenState();
}

class _PosBillingScreenState extends State<PosBillingScreen> {
  final List<Map<String, dynamic>> _cart = [];
  String _searchQuery = '';
  String _selectedCategory = 'All';
  bool _isProcessing = false;

  final TextEditingController _phoneController = TextEditingController();
  Map<String, dynamic>? _currentCustomerData;
  String? _currentCustomerId;
  bool _useLoyaltyPoints = false;
  bool _isSearchingCustomer = false;

  final List<String> _categories = [
    'All',
    'Herbal & Wellness',
    'Premium Tea Collection',
    'Natural Foods & Powders',
    'Seeds & Healthy Foods',
    'Beauty & Wellness',
  ];

  void _addToCart(Map<String, dynamic> product, int currentStock) {
    if (currentStock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Out of Stock! ⚠️'), backgroundColor: Colors.redAccent));
      return;
    }

    setState(() {
      int index = _cart.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        if (_cart[index]['qty'] < currentStock) {
          _cart[index]['qty']++;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Not enough stock available! ⚠️'), backgroundColor: Colors.orange));
        }
      } else {
        _cart.add({...product, 'qty': 1, 'stock': currentStock});
      }
    });
  }

  void _updateCartQty(int index, int change) {
    setState(() {
      int newQty = _cart[index]['qty'] + change;
      if (newQty > 0 && newQty <= _cart[index]['stock']) {
        _cart[index]['qty'] = newQty;
      } else if (newQty <= 0) {
        _cart.removeAt(index);
      }
    });
  }

  Future<void> _searchCustomer() async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) return;

    setState(() => _isSearchingCustomer = true);
    try {
      final query = await FirebaseFirestore.instance.collection('customers').where('phone', isEqualTo: phone).limit(1).get();
      if (query.docs.isNotEmpty) {
        setState(() {
          _currentCustomerId = query.docs.first.id;
          _currentCustomerData = query.docs.first.data() as Map<String, dynamic>;
          _useLoyaltyPoints = true;
        });
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Customer Found: ${_currentCustomerData!['name']} 🌟'), backgroundColor: Colors.green));
      } else {
        setState(() {
          _currentCustomerId = null;
          _currentCustomerData = null;
          _useLoyaltyPoints = false;
        });
        if(mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Customer not found!'), backgroundColor: Colors.orange));
      }
    } catch (e) {
      if(mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    } finally {
      if(mounted) setState(() => _isSearchingCustomer = false);
    }
  }

  void _clearCustomer() {
    setState(() {
      _phoneController.clear();
      _currentCustomerId = null;
      _currentCustomerData = null;
      _useLoyaltyPoints = false;
    });
  }

  Future<void> _processSale(double subTotal, double discount, double grandTotal, int pointsUsed, int pointsEarned) async {
    if (_cart.isEmpty) return;
    setState(() => _isProcessing = true);

    try {
      final batch = FirebaseFirestore.instance.batch();

      final orderRef = FirebaseFirestore.instance.collection('orders').doc();
      batch.set(orderRef, {
        'customerName': _currentCustomerData != null ? _currentCustomerData!['name'] : 'Walk-in Customer (POS)',
        'phone': _currentCustomerData != null ? _currentCustomerData!['phone'] : 'N/A',
        'address': 'In-Store Purchase',
        'items': _cart,
        'subTotal': subTotal,
        'discount': discount,
        'totalAmount': grandTotal,
        'pointsUsed': pointsUsed,
        'pointsEarned': pointsEarned,
        'status': 'Delivered',
        'orderType': 'POS',
        'orderDate': FieldValue.serverTimestamp(),
      });

      for (var item in _cart) {
        final productRef = FirebaseFirestore.instance.collection('products').doc(item['id']);
        batch.update(productRef, {
          'stock': FieldValue.increment(-(item['qty'] as int)),
          'qty': FieldValue.increment(-(item['qty'] as int)),
        });
      }

      if (_currentCustomerId != null) {
        final custRef = FirebaseFirestore.instance.collection('customers').doc(_currentCustomerId);
        batch.update(custRef, {
          'points': FieldValue.increment(pointsEarned - pointsUsed),
        });
      }

      await batch.commit();

      final printedItems = List<Map<String, dynamic>>.from(_cart);
      final customerPhone = _currentCustomerData != null ? _currentCustomerData!['phone'] : null;

      setState(() {
        _cart.clear();
        _clearCustomer();
        _isProcessing = false;
      });

      if (mounted) {
        _showReceiptDialog(grandTotal, printedItems, pointsEarned, pointsUsed, customerPhone);
      }
    } catch (e) {
      setState(() => _isProcessing = false);
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error processing sale: $e'), backgroundColor: Colors.red));
    }
  }

  // 🔴 අලුත්: PDF Bill එක හදන Function එක (Thermal Print සඳහා)
  Future<Uint8List> _generatePdf(String receiptNo, String date, double grandTotal, List<Map<String, dynamic>> items, int pointsEarned, int pointsUsed) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.roll80, // 80mm Thermal Printer එකට හරියන සයිස් එක
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Text('ZINGA PRODUCTS', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold)),
              pw.Text('Premium Natural Wellness', style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 10),
              pw.Text('Invoice / Receipt', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
              pw.Text('Receipt No: $receiptNo', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('Date: $date', style: const pw.TextStyle(fontSize: 10)),
              pw.SizedBox(height: 10),
              pw.Divider(),
              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('Item', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                    pw.Text('Total', style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
                  ]
              ),
              pw.Divider(),
              ...items.map((item) => pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(vertical: 2),
                  child: pw.Row(
                      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                      children: [
                        pw.Expanded(child: pw.Text('${item['name']} x${item['qty']}', style: const pw.TextStyle(fontSize: 11))),
                        pw.Text('Rs. ${(item['price'] * item['qty']).toStringAsFixed(0)}', style: const pw.TextStyle(fontSize: 11)),
                      ]
                  )
              )).toList(),
              pw.Divider(),
              if (pointsUsed > 0) ...[
                pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text('Loyalty Discount', style: const pw.TextStyle(fontSize: 11)),
                      pw.Text('- Rs. $pointsUsed', style: const pw.TextStyle(fontSize: 11)),
                    ]
                ),
                pw.SizedBox(height: 5),
              ],
              pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text('GRAND TOTAL:', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                    pw.Text('Rs. ${grandTotal.toStringAsFixed(0)}', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  ]
              ),
              pw.SizedBox(height: 15),
              pw.Text('Thank You for shopping with us!', style: const pw.TextStyle(fontSize: 10)),
              pw.Text('100% Natural & Organic', style: const pw.TextStyle(fontSize: 10)),
              if (pointsEarned > 0) ...[
                pw.SizedBox(height: 5),
                pw.Text('You earned $pointsEarned new points!', style: const pw.TextStyle(fontSize: 10)),
              ]
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  // 🔴 අලුත්: WhatsApp එකට යවන සුපිරි මැසේජ් එක හදන Function එක
  Future<void> _sendWhatsAppBill(String receiptNo, String date, double grandTotal, List<Map<String, dynamic>> items, int pointsUsed, String? customerPhone) async {
    String billText = '''
*ZINGA PRODUCTS* 🌿
Premium Natural Wellness

🧾 *Receipt:* $receiptNo
📅 *Date:* $date
------------------------
*Items:*
${items.map((i) => '▪️ ${i['name']} (x${i['qty']}) - Rs. ${(i['price'] * i['qty']).toStringAsFixed(0)}').join('\n')}
------------------------
${pointsUsed > 0 ? '🎁 Discount: - Rs. $pointsUsed\n' : ''}💰 *GRAND TOTAL: Rs. ${grandTotal.toStringAsFixed(0)}*

Thank You for shopping with us! 🙏
100% Natural & Organic.
''';

    String encodedText = Uri.encodeComponent(billText);
    String urlStr = 'https://wa.me/?text=$encodedText';

    // කස්ටමර්ව සර්ච් කරලා නම්බර් එක තිබුණොත් කෙලින්ම එයාටම යවනවා
    if (customerPhone != null && customerPhone.isNotEmpty && customerPhone != 'N/A') {
      String formattedPhone = customerPhone;
      if (formattedPhone.startsWith('0')) {
        formattedPhone = '94${formattedPhone.substring(1)}'; // 0 අයින් කරලා 94 දානවා
      }
      urlStr = 'https://wa.me/$formattedPhone?text=$encodedText';
    }

    final Uri url = Uri.parse(urlStr);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open WhatsApp!')));
    }
  }


  // Receipt Popup එක
  void _showReceiptDialog(double grandTotal, List<Map<String, dynamic>> items, int pointsEarned, int pointsUsed, String? customerPhone) {
    String receiptNo = 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';
    String date = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: Colors.white,
        child: Container(
          width: 400,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.network(
                'https://res.cloudinary.com/dbusjlwse/image/upload/v1786209593/un6igzhmoydrvnn1lsyt.png',
                height: 60,
                errorBuilder: (c, e, s) => const Icon(Icons.spa, size: 50, color: Colors.green),
              ),
              const SizedBox(height: 12),

              const Text('ZINGA PRODUCTS', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.black87, letterSpacing: 1.5)),
              const SizedBox(height: 8),

              const Text('Premium Natural Wellness', style: TextStyle(fontSize: 12, color: Colors.black54)),
              const SizedBox(height: 16),

              const Text('Invoice / Receipt', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 8),

              Text('Receipt No: $receiptNo', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87)),
              Text('Date: $date', style: const TextStyle(fontSize: 12, color: Colors.black54)),

              const SizedBox(height: 16),
              const Divider(color: Colors.black87, thickness: 1.5),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Item', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                  Text('Total', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87)),
                ],
              ),
              const Divider(color: Colors.black87, thickness: 1),

              ...items.map((item) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text('${item['name']}  x${item['qty']}', style: const TextStyle(fontSize: 13, color: Colors.black87, height: 1.3)),
                      ),
                      Text('Rs. ${(item['price'] * item['qty']).toStringAsFixed(0)}', style: const TextStyle(fontSize: 13, color: Colors.black87)),
                    ],
                  ),
                );
              }),

              const Divider(color: Colors.black87, thickness: 1.5),

              if (pointsUsed > 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Loyalty Discount', style: TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                    Text('- Rs. $pointsUsed', style: const TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('GRAND TOTAL:', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.black87)),
                  Text('Rs. ${grandTotal.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.black87)),
                ],
              ),

              const SizedBox(height: 24),
              const Text('Thank You for shopping with us!', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.black54, fontSize: 13)),
              const SizedBox(height: 4),
              const Text('100% Natural & Organic', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13)),

              if (pointsEarned > 0) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
                  child: Text('🌟 You earned $pointsEarned new points!', style: TextStyle(color: Colors.orange.shade800, fontSize: 11, fontWeight: FontWeight.bold)),
                ),
              ],

              const SizedBox(height: 32),

              // 🔴 අලුත්: Print සහ WhatsApp බොත්තම් 2
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF25D366), // WhatsApp Green
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                      ),
                      onPressed: () {
                        _sendWhatsAppBill(receiptNo, date, grandTotal, items, pointsUsed, customerPhone);
                      },
                      icon: const Icon(Icons.chat_rounded, size: 18),
                      label: const Text('WhatsApp', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD4AF37),
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                      ),
                      onPressed: () {
                        // 🔴 මෙතනින් PDF එක හදලා Auto Print Layout එකට යවනවා
                        Printing.layoutPdf(
                          onLayout: (PdfPageFormat format) async => await _generatePdf(receiptNo, date, grandTotal, items, pointsEarned, pointsUsed),
                        );
                      },
                      icon: const Icon(Icons.print_rounded, size: 18),
                      label: const Text('Print Bill', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Close window', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              ),
            ],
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

    double subTotal = _cart.fold(0, (sum, item) => sum + ((item['price'] as double) * (item['qty'] as int)));
    double discount = 0.0;
    int pointsUsed = 0;

    if (_currentCustomerData != null && _useLoyaltyPoints) {
      int availablePoints = _currentCustomerData!['points'] ?? 0;
      if (availablePoints > subTotal) {
        discount = subTotal;
        pointsUsed = subTotal.toInt();
      } else {
        discount = availablePoints.toDouble();
        pointsUsed = availablePoints;
      }
    }

    double grandTotal = subTotal - discount;
    int pointsEarned = _currentCustomerData != null ? (grandTotal / 100).floor() : 0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('POS Billing 🛒', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            Text('Manage in-store sales, apply loyalty points & print receipts.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
            const SizedBox(height: 24),

            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                onChanged: (val) => setState(() => _searchQuery = val.toLowerCase()),
                                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                                decoration: InputDecoration(
                                  hintText: 'Search product...',
                                  hintStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                                  prefixIcon: Icon(Icons.search, color: primaryGold),
                                  filled: true,
                                  fillColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(color: isDark ? const Color(0xFF1A1A1A) : Colors.white, borderRadius: BorderRadius.circular(12)),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedCategory,
                                  dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                                  style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold),
                                  items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                                  onChanged: (val) => setState(() => _selectedCategory = val!),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),

                        Expanded(
                          child: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance.collection('products').snapshots(),
                            builder: (context, snapshot) {
                              if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No products available.'));

                              final allProducts = snapshot.data!.docs;
                              final displayProducts = allProducts.where((doc) {
                                final data = doc.data() as Map<String, dynamic>;
                                final cat = data['category'] ?? '';
                                final name = (data['name'] ?? '').toString().toLowerCase();
                                return (_selectedCategory == 'All' || cat == _selectedCategory) && (_searchQuery.isEmpty || name.contains(_searchQuery));
                              }).toList();

                              return GridView.builder(
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: isMobile ? 2 : 3,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 0.85,
                                ),
                                itemCount: displayProducts.length,
                                itemBuilder: (context, index) {
                                  final doc = displayProducts[index];
                                  final prod = doc.data() as Map<String, dynamic>;

                                  double price = double.tryParse(prod['price'].toString()) ?? 0.0;
                                  int stock = prod['stock'] ?? prod['qty'] ?? 0;
                                  bool outOfStock = stock <= 0;

                                  return InkWell(
                                    onTap: outOfStock ? null : () => _addToCart({'id': doc.id, 'name': prod['name'], 'price': price}, stock),
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isDark ? const Color(0xFF141414) : Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: outOfStock ? Colors.red.withAlpha(50) : (isDark ? Colors.white10 : Colors.black12)),
                                      ),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            child: ClipRRect(
                                              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                              child: Stack(
                                                fit: StackFit.expand,
                                                children: [
                                                  Image.network(prod['image'] ?? '', fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.image, color: Colors.grey, size: 40)),
                                                  if (outOfStock) Container(color: Colors.white.withAlpha(150), child: const Center(child: Text('OUT OF STOCK', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold))))
                                                ],
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(prod['name'] ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                                                const SizedBox(height: 4),
                                                Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text('Rs. $price', style: TextStyle(color: primaryGold, fontWeight: FontWeight.w900)),
                                                    Text('Qty: $stock', style: TextStyle(color: outOfStock ? Colors.red : Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                                                  ],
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
                        ),
                      ],
                    ),
                  ),

                  if (!isMobile) const SizedBox(width: 24),

                  if (!isMobile || _cart.isNotEmpty)
                    Expanded(
                      flex: 1,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryGold.withAlpha(50)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text('Current Bill 🧾', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _phoneController,
                                    keyboardType: TextInputType.phone,
                                    style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontSize: 14),
                                    decoration: InputDecoration(
                                      hintText: 'Customer Phone...',
                                      hintStyle: const TextStyle(fontSize: 12),
                                      isDense: true,
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onSubmitted: (_) => _searchCustomer(),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                _currentCustomerData == null
                                    ? IconButton(
                                  icon: _isSearchingCustomer ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.search, color: Colors.blueAccent),
                                  onPressed: _searchCustomer,
                                )
                                    : IconButton(icon: const Icon(Icons.clear, color: Colors.redAccent), onPressed: _clearCustomer),
                              ],
                            ),

                            if (_currentCustomerData != null)
                              Container(
                                margin: const EdgeInsets.only(top: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: primaryGold.withAlpha(20), borderRadius: BorderRadius.circular(8), border: Border.all(color: primaryGold.withAlpha(50))),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('👤 ${_currentCustomerData!['name']}', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                                        Text('⭐ ${_currentCustomerData!['points']} Pts', style: TextStyle(fontWeight: FontWeight.bold, color: primaryGold)),
                                      ],
                                    ),
                                    if ((_currentCustomerData!['points'] ?? 0) > 0)
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          const Text('Apply Points (Discount)', style: TextStyle(fontSize: 12)),
                                          Switch(
                                            value: _useLoyaltyPoints,
                                            activeColor: primaryGold,
                                            onChanged: (val) => setState(() => _useLoyaltyPoints = val),
                                          ),
                                        ],
                                      )
                                  ],
                                ),
                              ),

                            const Divider(height: 24),

                            Expanded(
                              child: _cart.isEmpty
                                  ? Center(child: Text('Cart is empty. Add products.', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)))
                                  : ListView.separated(
                                itemCount: _cart.length,
                                separatorBuilder: (c, i) => const Divider(height: 8),
                                itemBuilder: (context, index) {
                                  final item = _cart[index];
                                  return Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(item['name'], style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 13)),
                                            Text('Rs. ${item['price']} x ${item['qty']}', style: const TextStyle(color: Colors.grey, fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          IconButton(icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent, size: 18), onPressed: () => _updateCartQty(index, -1), constraints: const BoxConstraints(), padding: const EdgeInsets.all(4)),
                                          Text('${item['qty']}', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                                          IconButton(icon: Icon(Icons.add_circle_outline, color: primaryGold, size: 18), onPressed: () => _updateCartQty(index, 1), constraints: const BoxConstraints(), padding: const EdgeInsets.all(4)),
                                        ],
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),

                            const Divider(),

                            Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Sub Total:'), Text('Rs. $subTotal', style: const TextStyle(fontWeight: FontWeight.bold))]),
                                if (discount > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Loyalty Discount (-$pointsUsed Pts):', style: const TextStyle(color: Colors.redAccent, fontSize: 12)), Text('- Rs. $discount', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold))]),
                                  ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Grand Total:', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white70 : Colors.black87)),
                                    Text('Rs. $grandTotal', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: primaryGold)),
                                  ],
                                ),
                                if (pointsEarned > 0)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text('+$pointsEarned Points will be added 🌟', textAlign: TextAlign.right, style: const TextStyle(color: Colors.orange, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                              ],
                            ),

                            const SizedBox(height: 16),

                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 20),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: _cart.isEmpty || _isProcessing ? null : () => _processSale(subTotal, discount, grandTotal, pointsUsed, pointsEarned),
                              icon: _isProcessing
                                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Icon(Icons.check_circle_rounded),
                              label: Text(_isProcessing ? 'Processing...' : 'Complete Checkout', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}