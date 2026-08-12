// lib/features/inventory/presentation/providers/inventory_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../data/models/product_model.dart';

// 1. Firebase එකෙන් Products ටික Live ගන්න Provider එක
final productsStreamProvider = StreamProvider<List<ProductModel>>((ref) {
  return FirebaseFirestore.instance
      .collection('products')
      .orderBy('updatedAt', descending: true)
      .snapshots()
      .map((snapshot) {
    return snapshot.docs
        .map((doc) => ProductModel.fromMap(doc.data(), doc.id))
        .toList();
  });
});

// 2. අලුත් Product එකක් Database එකට දාන සර්විස් එක
final inventoryServiceProvider = Provider((ref) => InventoryService());

class InventoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> addProduct(ProductModel product) async {
    try {
      await _firestore.collection('products').add(product.toMap());
      return true;
    } catch (e) {
      print("Error adding product: $e");
      return false;
    }
  }
}