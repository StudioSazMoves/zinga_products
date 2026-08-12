// lib/features/customers/data/services/customer_address_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/delivery_address_model.dart';
import '../../domain/models/billing_address_model.dart';
import '../../domain/validators/address_validator.dart';
import '../../domain/exceptions/customer_exception.dart';

/// Enterprise Service for managing Customer Addresses.
/// Ready for future logistics and delivery integrations.
class CustomerAddressService {
  final FirebaseFirestore _firestore;

  CustomerAddressService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Adds a new delivery address and optionally sets it as default.
  Future<DeliveryAddressModel> addDeliveryAddress(DeliveryAddressModel address) async {
    AddressValidator.validateDeliveryAddress(address);

    try {
      final batch = _firestore.batch();
      final collectionRef = _firestore
          .collection('customers')
          .doc(address.customerId)
          .collection('delivery_addresses');

      // If this is set as default, unset previous defaults
      if (address.isDefault) {
        final previousDefaults = await collectionRef.where('isDefault', isEqualTo: true).get();
        for (var doc in previousDefaults.docs) {
          batch.update(doc.reference, {'isDefault': false});
        }
      }

      final docRef = collectionRef.doc(address.id);
      batch.set(docRef, address.toJson());

      await batch.commit();
      return address;
    } on FirebaseException catch (e) {
      throw CustomerException('Failed to add delivery address: ${e.message}');
    }
  }

  /// Adds a new billing address and optionally sets it as default.
  Future<BillingAddressModel> addBillingAddress(BillingAddressModel address) async {
    AddressValidator.validateBillingAddress(address);

    try {
      final batch = _firestore.batch();
      final collectionRef = _firestore
          .collection('customers')
          .doc(address.customerId)
          .collection('billing_addresses');

      // If this is set as default, unset previous defaults
      if (address.isDefault) {
        final previousDefaults = await collectionRef.where('isDefault', isEqualTo: true).get();
        for (var doc in previousDefaults.docs) {
          batch.update(doc.reference, {'isDefault': false});
        }
      }

      final docRef = collectionRef.doc(address.id);
      batch.set(docRef, address.toJson());

      await batch.commit();
      return address;
    } on FirebaseException catch (e) {
      throw CustomerException('Failed to add billing address: ${e.message}');
    }
  }

  /// Retrieves all delivery addresses for a specific customer.
  Future<List<DeliveryAddressModel>> getDeliveryAddresses(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('customers')
          .doc(customerId)
          .collection('delivery_addresses')
          .get();

      return snapshot.docs
          .map((doc) => DeliveryAddressModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw CustomerException('Failed to fetch delivery addresses: $e');
    }
  }

  /// Retrieves all billing addresses for a specific customer.
  Future<List<BillingAddressModel>> getBillingAddresses(String customerId) async {
    try {
      final snapshot = await _firestore
          .collection('customers')
          .doc(customerId)
          .collection('billing_addresses')
          .get();

      return snapshot.docs
          .map((doc) => BillingAddressModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw CustomerException('Failed to fetch billing addresses: $e');
    }
  }
}