// lib/features/sales/presentation/widgets/shopping_cart.dart

import 'package:flutter/material.dart';

/// Enterprise Shopping Cart widget for POS transactions with quantity and discount adjustments.
class ShoppingCartWidget extends StatelessWidget {
  final List<Map<String, dynamic>> cartItems;
  final Function(int index) onIncrement;
  final Function(int index) onDecrement;
  final Function(int index) onDelete;
  final VoidCallback onCheckout;
  final double subTotal;
  final double discount;
  final double tax;
  final double grandTotal;

  const ShoppingCartWidget({
    super.key,
    required this.cartItems,
    required this.onIncrement,
    required this.onDecrement,
    required this.onDelete,
    required this.onCheckout,
    required this.subTotal,
    required this.discount,
    required this.tax,
    required this.grandTotal,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(left: BorderSide(color: Colors.grey.shade300)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.teal.withValues(alpha: 0.05),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: const [
                Text('Current Sale / Cart', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Icon(Icons.shopping_cart_outlined, color: Colors.teal),
              ],
            ),
          ),
          Expanded(
            child: cartItems.isEmpty
                ? const Center(
              child: Text('Cart is empty', style: TextStyle(color: Colors.grey)),
            )
                : ListView.separated(
              itemCount: cartItems.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = cartItems[index];
                final qty = (item['quantity'] as num?)?.toDouble() ?? 1.0;
                final price = (item['price'] as num?)?.toDouble() ?? 0.0;
                return ListTile(
                  title: Text(item['name'] as String, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                  subtitle: Text('LKR ${price.toStringAsFixed(2)} each'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline, size: 18),
                        onPressed: () => onDecrement(index),
                      ),
                      Text('${qty.toInt()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline, size: 18),
                        onPressed: () => onIncrement(index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        onPressed: () => onDelete(index),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(top: BorderSide(color: Colors.grey.shade300)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Subtotal'),
                    Text('LKR ${subTotal.toStringAsFixed(2)}'),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Discount'),
                    Text('- LKR ${discount.toStringAsFixed(2)}', style: const TextStyle(color: Colors.red)),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Tax (VAT)'),
                    Text('LKR ${tax.toStringAsFixed(2)}'),
                  ],
                ),
                const Divider(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Grand Total', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    Text('LKR ${grandTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal)),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: cartItems.isEmpty ? null : onCheckout,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    icon: const Icon(Icons.payment_rounded),
                    label: const Text('Proceed to Checkout', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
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