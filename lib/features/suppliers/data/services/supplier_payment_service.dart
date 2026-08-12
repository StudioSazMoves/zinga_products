// lib/features/suppliers/data/services/supplier_payment_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/supplier_payment_model.dart';
import '../../domain/models/payment_history_model.dart';
import '../../domain/exceptions/supplier_exception.dart';

/// Enterprise Service for managing Supplier Payments and Accounts Payable.
/// Uses Firestore Transactions to guarantee financial accuracy.
class SupplierPaymentService {
  final FirebaseFirestore _firestore;

  SupplierPaymentService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Records a supplier payment atomically, updates outstanding balance, and logs history.
  Future<void> processPayment(SupplierPaymentModel payment) async {
    final supplierRef = _firestore.collection('suppliers').doc(payment.supplierId);
    final paymentRef = _firestore.collection('supplier_payments').doc(payment.paymentId);
    final historyRef = _firestore.collection('supplier_ledger').doc('LEDG_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final supplierSnapshot = await tx.get(supplierRef);

        double currentBalance = 0.0;
        if (supplierSnapshot.exists && supplierSnapshot.data() != null) {
          currentBalance = (supplierSnapshot.data()!['outstandingBalance'] as num?)?.toDouble() ?? 0.0;
        }

        // Reduce outstanding balance based on payment
        final newBalance = currentBalance - payment.amountPaid;

        // 1. Update Supplier Outstanding Balance
        tx.set(supplierRef, {'outstandingBalance': newBalance < 0 ? 0.0 : newBalance}, SetOptions(merge: true));

        // 2. Save Payment Record
        tx.set(paymentRef, payment.toJson());

        // 3. Save Ledger History Entry
        final history = PaymentHistoryModel(
          ledgerId: historyRef.id,
          supplierId: payment.supplierId,
          ledgerType: PaymentLedgerType.credit,
          amount: payment.amountPaid,
          description: 'Payment processed via ${payment.paymentMethod.name}',
          referenceId: payment.paymentId,
          timestamp: DateTime.now(),
        );
        tx.set(historyRef, history.toJson());
      });
    } on FirebaseException catch (e) {
      throw SupplierSyncException('Payment transaction failed: ${e.message}');
    }
  }

  /// Retrieves payment history for a specific supplier.
  Future<List<SupplierPaymentModel>> getSupplierPayments(String supplierId) async {
    try {
      final snapshot = await _firestore
          .collection('supplier_payments')
          .where('supplierId', isEqualTo: supplierId)
          .get();

      return snapshot.docs
          .map((doc) => SupplierPaymentModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw SupplierException('Failed to fetch supplier payments: $e');
    }
  }
}