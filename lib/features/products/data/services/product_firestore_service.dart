// lib/features/products/data/services/product_firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/product_model.dart';
import '../../domain/exceptions/product_exception.dart';

/// Handles all direct interactions with Firebase Cloud Firestore.
/// Built with Offline Cache enabled by default in the Firebase SDK.
class ProductFirestoreService {
  final FirebaseFirestore _firestore;
  final String _collectionPath = 'products';

  ProductFirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Pushes a new product to Firestore.
  Future<void> createProductDocument(ProductModel product) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(product.productId)
          .set(product.toJson());
    } on FirebaseException catch (e) {
      throw ProductSyncException('Firestore Create Error: ${e.message}');
    }
  }

  /// Updates an existing product in Firestore.
  Future<void> updateProductDocument(ProductModel product) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(product.productId)
          .update(product.toJson());
    } on FirebaseException catch (e) {
      throw ProductSyncException('Firestore Update Error: ${e.message}');
    }
  }

  /// Realtime Stream of Products for the Dashboard.
  /// Automatically uses offline cache if the network drops.
  Stream<List<ProductModel>> getProductsStream({String? categoryId}) {
    Query query = _firestore.collection(_collectionPath);

    if (categoryId != null) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    return query
        .where('status', isNotEqualTo: 'discontinued') // Hide soft-deleted
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList());
  }

  /// Fetches a single product from Firestore (prioritizes cache if offline).
  Future<ProductModel?> getProduct(String productId) async {
    try {
      final doc = await _firestore.collection(_collectionPath).doc(productId).get();
      if (doc.exists && doc.data() != null) {
        return ProductModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw ProductException('Failed to fetch product: $e');
    }
  }
}