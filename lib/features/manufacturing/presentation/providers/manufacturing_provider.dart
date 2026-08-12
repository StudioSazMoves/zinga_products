// lib/features/manufacturing/presentation/providers/manufacturing_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zinga_products/features/inventory/data/models/product_model.dart';

final manufacturingProvider = Provider((ref) => ManufacturingService());

class ManufacturingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<bool> produceBatch(ProductModel product, int quantity, String notes) async {
    try {
      WriteBatch batch = _firestore.batch();

      // 1. නිෂ්පාදන වාර්තාව (Production Record) සේව් කරනවා
      DocumentReference prodRef = _firestore.collection('productions').doc();
      batch.set(prodRef, {
        'productId': product.id,
        'productName': product.name,
        'quantityProduced': quantity,
        'notes': notes,
        'date': FieldValue.serverTimestamp(),
      });

      // 2. ඒ එක්කම Inventory එකේ තොගය (Stock එක) වැඩි කරනවා
      DocumentReference stockRef = _firestore.collection('products').doc(product.id);
      batch.update(stockRef, {
        'stock': FieldValue.increment(quantity)
      });

      await batch.commit();
      return true;
    } catch (e) {
      print("Manufacturing Error: $e");
      return false;
    }
  }
}