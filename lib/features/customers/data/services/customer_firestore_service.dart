// lib/features/customers/data/services/customer_firestore_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/customer_model.dart';
import '../../domain/exceptions/customer_exception.dart';

/// Handles all direct interactions with Firebase Cloud Firestore.
/// Built with Offline Cache enabled by default in the Firebase SDK.
class CustomerFirestoreService {
  final FirebaseFirestore _firestore;
  final String _collectionPath = 'customers';

  CustomerFirestoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Pushes a new customer to Firestore.
  Future<void> createCustomerDocument(CustomerModel customer) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(customer.customerId)
          .set(customer.toJson());
    } on FirebaseException catch (e) {
      throw CustomerSyncException('Firestore Create Error: ${e.message}');
    }
  }

  /// Updates an existing customer in Firestore.
  Future<void> updateCustomerDocument(CustomerModel customer) async {
    try {
      await _firestore
          .collection(_collectionPath)
          .doc(customer.customerId)
          .update(customer.toJson());
    } on FirebaseException catch (e) {
      throw CustomerSyncException('Firestore Update Error: ${e.message}');
    }
  }

  /// Realtime Stream of Customers for CRM Dashboards.
  /// Automatically uses offline cache if the network drops.
  Stream<List<CustomerModel>> getCustomersStream({String? customerGroup}) {
    Query query = _firestore.collection(_collectionPath);

    if (customerGroup != null) {
      query = query.where('customerGroup', isEqualTo: customerGroup);
    }

    return query
        .where('status', isNotEqualTo: 'inactive') // Hide soft-deleted customers by default
        .snapshots()
        .map((snapshot) => snapshot.docs
        .map((doc) => CustomerModel.fromJson(doc.data() as Map<String, dynamic>))
        .toList());
  }

  /// Fetches a single customer from Firestore (prioritizes cache if offline).
  Future<CustomerModel?> getCustomer(String customerId) async {
    try {
      final doc = await _firestore.collection(_collectionPath).doc(customerId).get();
      if (doc.exists && doc.data() != null) {
        return CustomerModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw CustomerException('Failed to fetch customer: $e');
    }
  }
}