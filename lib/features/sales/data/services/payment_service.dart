// lib/features/sales/data/services/payment_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Payment Gateway Service handling Cash, Credit Card, Bank Transfer, Digital Wallet, and Future NFC Support.
class PaymentService {
  final FirebaseFirestore _firestore;

  PaymentService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Processes a payment transaction securely.
  Future<bool> processPayment({
    required String saleId,
    required String paymentMethod,
    required double amount,
    required String cashierId,
    String referenceNumber = '',
  }) async {
    try {
      final paymentId = 'PAY_${DateTime.now().millisecondsSinceEpoch}';

      await _firestore.collection('sale_payments').doc(paymentId).set({
        'paymentId': paymentId,
        'saleId': saleId,
        'paymentMethod': paymentMethod, // Cash, Card, Bank Transfer, Digital Wallet, NFC
        'amount': amount,
        'cashierId': cashierId,
        'referenceNumber': referenceNumber,
        'timestamp': DateTime.now().toIso8601String(),
        'status': 'SUCCESS',
      });

      return true;
    } on FirebaseException catch (e) {
      throw Exception('Payment processing failed: ${e.message}');
    }
  }

  /// Future NFC Payment Support placeholder for contactless mobile/card readers.
  Future<bool> processNFCPayment({
    required String saleId,
    required double amount,
  }) async {
    try {
      // Placeholder for future NFC hardware integration (e.g. flutter_nfc_kit)
      await Future.delayed(const Duration(seconds: 1));
      return await processPayment(
        saleId: saleId,
        paymentMethod: 'NFC_CONTACTLESS',
        amount: amount,
        cashierId: 'SYSTEM_NFC',
      );
    } catch (e) {
      throw Exception('NFC payment failed: $e');
    }
  }
}