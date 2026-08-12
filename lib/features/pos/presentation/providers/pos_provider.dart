// lib/features/pos/presentation/providers/pos_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zinga_products/features/inventory/data/models/product_model.dart';
import 'package:zinga_products/features/pos/data/models/cart_item_model.dart';

// Cart එක පාලනය කරන Notifier එක
class CartNotifier extends Notifier<List<CartItem>> {
  @override
  List<CartItem> build() => [];

  // Cart එකට බඩුවක් දානවා
  void addToCart(ProductModel product) {
    final existingIndex = state.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      // Riverpod වලට ගැළපෙන විදිහට State එක Update කිරීම
      state = [
        for (int i = 0; i < state.length; i++)
          if (i == existingIndex)
            CartItem(product: state[i].product, quantity: state[i].quantity + 1)
          else
            state[i]
      ];
    } else {
      state = [...state, CartItem(product: product)];
    }
  }

  // ප්‍රමාණය (Quantity) වෙනස් කරනවා
  void updateQuantity(String productId, int delta) {
    final existingIndex = state.indexWhere((item) => item.product.id == productId);
    if (existingIndex >= 0) {
      final newQty = state[existingIndex].quantity + delta;
      if (newQty > 0) {
        state = [
          for (int i = 0; i < state.length; i++)
            if (i == existingIndex)
              CartItem(product: state[i].product, quantity: newQty)
            else
              state[i]
        ];
      } else {
        removeFromCart(productId);
      }
    }
  }

  // Cart එකෙන් අයින් කරනවා
  void removeFromCart(String productId) {
    state = state.where((item) => item.product.id != productId).toList();
  }

  // බිල ගහලා ඉවර වුණාම Cart එක හිස් කරනවා
  void clearCart() => state = [];

  // මුළු බිලේ ගාණ
  double get cartTotal => state.fold(0, (sum, item) => sum + item.total);
}

final cartProvider = NotifierProvider<CartNotifier, List<CartItem>>(() => CartNotifier());

// බිල Checkout කරන (Database එකෙන් බඩු අඩු කරන) Service එක
final checkoutProvider = Provider((ref) => CheckoutService());

class CheckoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> processCheckout(List<CartItem> cartItems, double totalAmount) async {
    try {
      WriteBatch batch = _firestore.batch();

      // 1. Order එකක් විදිහට Save කරනවා
      DocumentReference orderRef = _firestore.collection('orders').doc();
      batch.set(orderRef, {
        'totalAmount': totalAmount,
        'date': FieldValue.serverTimestamp(),
        'items': cartItems.map((item) => {
          'productId': item.product.id,
          'name': item.product.name,
          'qty': item.quantity,
          'price': item.product.price,
        }).toList(),
        'status': 'completed', // Dashboard එකේ Total Revenue එකට මේක ඕනේ
      });

      // 2. Inventory එකෙන් (Products වලින්) තොගය අඩු කරනවා
      for (var item in cartItems) {
        DocumentReference productRef = _firestore.collection('products').doc(item.product.id);
        batch.update(productRef, {
          'stock': FieldValue.increment(-item.quantity)
        });
      }

      await batch.commit();
      return true;
    } catch (e) {
      print("Checkout Error: $e");
      return false;
    }
  }
}