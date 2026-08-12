// lib/features/sales/presentation/screens/pos_screen.dart

import 'package:flutter/material.dart';
import '../widgets/product_grid.dart';
import '../widgets/shopping_cart.dart';
import '../widgets/checkout_dialog.dart';
import '../widgets/receipt_preview.dart';

/// Master POS Screen combining product grid, barcode search, and shopping cart.
class POSScreen extends StatefulWidget {
  const POSScreen({super.key});

  @override
  State<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends State<POSScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _barcodeController = TextEditingController();

  final List<Map<String, dynamic>> _allProducts = [
    {'id': 'P001', 'name': 'Zinga Herbal Tonic 500ml', 'price': 1250.0, 'stock': 45},
    {'id': 'P002', 'name': 'Ayurvedic Pain Relief Oil', 'price': 850.0, 'stock': 30},
    {'id': 'P003', 'name': 'Immunity Booster Capsules', 'price': 2100.0, 'stock': 15},
    {'id': 'P004', 'name': 'Herbal Face Wash 100ml', 'price': 650.0, 'stock': 60},
    {'id': 'P005', 'name': 'Natural Hair Growth Serum', 'price': 1800.0, 'stock': 25},
  ];

  List<Map<String, dynamic>> _filteredProducts = [];
  final List<Map<String, dynamic>> _cartItems = [];
  final String _selectedCustomer = 'Walk-in Customer';

  @override
  void initState() {
    super.initState();
    _filteredProducts = _allProducts;
  }

  void _filterProducts(String query) {
    setState(() {
      _filteredProducts = _allProducts
          .where((p) => (p['name'] as String).toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _addToCart(Map<String, dynamic> product) {
    setState(() {
      final existingIndex = _cartItems.indexWhere((item) => item['id'] == product['id']);
      if (existingIndex >= 0) {
        _cartItems[existingIndex]['quantity'] = (_cartItems[existingIndex]['quantity'] as num) + 1;
      } else {
        _cartItems.add({
          'id': product['id'],
          'name': product['name'],
          'price': product['price'],
          'quantity': 1.0,
        });
      }
    });
  }

  void _incrementCart(int index) {
    setState(() {
      _cartItems[index]['quantity'] = (_cartItems[index]['quantity'] as num) + 1;
    });
  }

  void _decrementCart(int index) {
    setState(() {
      final currentQty = (_cartItems[index]['quantity'] as num);
      if (currentQty > 1) {
        _cartItems[index]['quantity'] = currentQty - 1;
      } else {
        _cartItems.removeAt(index);
      }
    });
  }

  void _removeFromCart(int index) {
    setState(() {
      _cartItems.removeAt(index);
    });
  }

  double get _subTotal => _cartItems.fold(0.0, (sum, item) => sum + ((item['price'] as num) * (item['quantity'] as num)));
  double get _discount => 0.0;
  double get _tax => _subTotal * 0.0;
  double get _grandTotal => _subTotal - _discount + _tax;

  void _openCheckout() {
    showDialog(
      context: context,
      builder: (context) => CheckoutDialog(
        grandTotal: _grandTotal,
        onCompletePayment: (method, paidAmount) {
          final balance = paidAmount - _grandTotal;
          showDialog(
            context: context,
            builder: (context) => ReceiptPreviewWidget(
              invoiceNumber: 'INV-${DateTime.now().millisecondsSinceEpoch}',
              customerName: _selectedCustomer,
              items: List.from(_cartItems),
              subTotal: _subTotal,
              discount: _discount,
              tax: _tax,
              grandTotal: _grandTotal,
              paidAmount: paidAmount,
              balance: balance,
              paymentMethod: method,
              onPrint: () {
                setState(() => _cartItems.clear());
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Receipt printed & Sale completed successfully!')),
                );
              },
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZINGA PRODUCTS - Enterprise POS'),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Chip(
                avatar: const Icon(Icons.person, size: 16),
                label: Text(_selectedCustomer),
              ),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: _filterProducts,
                          decoration: const InputDecoration(
                            hintText: 'Search product by name...',
                            prefixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _barcodeController,
                          onSubmitted: (barcode) {
                            final found = _allProducts.firstWhere(
                                  (p) => p['id'] == barcode,
                              orElse: () => {},
                            );
                            if (found.isNotEmpty) {
                              _addToCart(found);
                              _barcodeController.clear();
                            }
                          },
                          decoration: const InputDecoration(
                            hintText: 'Scan Barcode / Enter ID...',
                            prefixIcon: Icon(Icons.qr_code_scanner),
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ProductGridWidget(
                    products: _filteredProducts,
                    onProductSelected: _addToCart,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: ShoppingCartWidget(
              cartItems: _cartItems,
              onIncrement: _incrementCart,
              onDecrement: _decrementCart,
              onDelete: _removeFromCart,
              onCheckout: _openCheckout,
              subTotal: _subTotal,
              discount: _discount,
              tax: _tax,
              grandTotal: _grandTotal,
            ),
          ),
        ],
      ),
    );
  }
}