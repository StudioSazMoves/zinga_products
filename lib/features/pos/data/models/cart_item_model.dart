// lib/features/pos/data/models/cart_item_model.dart
import '../../../inventory/data/models/product_model.dart';

import '../../inventory/data/models/product_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  double get total => product.price * quantity;
}