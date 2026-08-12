// lib/features/pos/presentation/screens/pos_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zinga_products/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:zinga_products/features/pos/presentation/providers/pos_provider.dart';

class PosScreen extends ConsumerWidget {
  const PosScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        title: const Text('POS & Billing', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF0A5C27),
        elevation: 0,
      ),
      body: Row(
        children: [
          // වම් පැත්ත: Products ලිස්ට් එක
          Expanded(
            flex: 7,
            child: _buildProductsSection(ref),
          ),
          // දකුණු පැත්ත: බිල (Cart එක)
          Container(width: 1, color: Colors.grey.shade300),
          Expanded(
            flex: 3,
            child: _buildCartSection(context, ref),
          ),
        ],
      ),
    );
  }

  // Products පෙන්වන කොටස
  Widget _buildProductsSection(WidgetRef ref) {
    final productsAsync = ref.watch(productsStreamProvider);

    return productsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return const Center(child: Text('No products available for sale.', style: TextStyle(color: Colors.grey, fontSize: 18)));
        }
        return GridView.builder(
          padding: const EdgeInsets.all(24),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 220,
            mainAxisExtent: 240,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            final outOfStock = product.stock <= 0;

            return InkWell(
              onTap: outOfStock ? null : () => ref.read(cartProvider.notifier).addToCart(product),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: outOfStock ? Colors.grey.shade200 : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2, size: 50, color: outOfStock ? Colors.grey : const Color(0xFF0A5C27)),
                      const SizedBox(height: 12),
                      Text(
                        product.name,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: outOfStock ? Colors.grey : Colors.black87),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text('Rs. ${product.price.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFFD4AF37))),
                      const SizedBox(height: 8),
                      Text(
                        outOfStock ? 'Out of Stock' : 'Stock: ${product.stock}',
                        style: TextStyle(color: outOfStock ? Colors.red : Colors.green, fontWeight: FontWeight.bold, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: Color(0xFF0A5C27))),
      error: (e, stack) => Center(child: Text('Error: $e')),
    );
  }

  // Cart එක පෙන්වන කොටස
  Widget _buildCartSection(BuildContext context, WidgetRef ref) {
    final cartItems = ref.watch(cartProvider);
    final total = ref.watch(cartProvider.notifier).cartTotal;

    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFF0A5C27).withOpacity(0.05),
            child: const Row(
              children: [
                Icon(Icons.shopping_cart, color: Color(0xFF0A5C27)),
                SizedBox(width: 10),
                Text('Current Bill', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0A5C27))),
              ],
            ),
          ),
          Expanded(
            child: cartItems.isEmpty
                ? const Center(
              child: Text('Cart is empty', style: TextStyle(color: Colors.grey, fontSize: 16)),
            )
                : ListView.builder(
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                final item = cartItems[index];
                return ListTile(
                  title: Text(item.product.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('Rs. ${item.product.price.toStringAsFixed(2)} x ${item.quantity}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                        onPressed: () => ref.read(cartProvider.notifier).updateQuantity(item.product.id, -1),
                      ),
                      Text('${item.quantity}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                        onPressed: () => ref.read(cartProvider.notifier).updateQuantity(item.product.id, 1),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Amount', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey)),
                    Text('Rs. ${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Color(0xFF0A5C27))),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: cartItems.isEmpty ? null : () async {
                      final success = await ref.read(checkoutProvider).processCheckout(cartItems, total);
                      if (success) {
                        ref.read(cartProvider.notifier).clearCart();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Payment Successful! Bill Created.'), backgroundColor: Colors.green),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4AF37),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('PROCESS PAYMENT', style: TextStyle(color: Colors.black, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}