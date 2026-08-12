// category_firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/category_model.dart';

/// Enterprise Firestore Service for Category Management.
/// Handles secure cloud CRUD operations and real-time synchronization.
class CategoryFirestoreService {
  final FirebaseFirestore _firestore;
  static const String _collection = 'categories';

  const CategoryFirestoreService(this._firestore);

  Future<void> createCategory(CategoryModel category) async {
    await _firestore.collection(_collection).doc(category.categoryId).set(category.toJson());
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _firestore.collection(_collection).doc(category.categoryId).update(category.toJson());
  }

  Future<void> deleteCategory(String categoryId) async {
    await _firestore.collection(_collection).doc(categoryId).delete();
  }

  Future<CategoryModel?> getCategoryById(String categoryId) async {
    final doc = await _firestore.collection(_collection).doc(categoryId).get();
    if (doc.exists && doc.data() != null) {
      return CategoryModel.fromJson(doc.data()!);
    }
    return null;
  }

  Future<List<CategoryModel>> getAllCategories() async {
    final snapshot = await _firestore.collection(_collection).get();
    return snapshot.docs.map((doc) => CategoryModel.fromJson(doc.data())).toList();
  }

  /// Real-time stream for live category updates across client apps.
  Stream<List<CategoryModel>> streamCategories() {
    return _firestore.collection(_collection).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => CategoryModel.fromJson(doc.data())).toList();
    });
  }
}