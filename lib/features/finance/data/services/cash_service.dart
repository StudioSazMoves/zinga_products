// lib/features/finance/data/services/cash_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Cash Management Service supporting Cash In, Cash Out, and Daily Cash Closing floats.
class CashService {
  final FirebaseFirestore _firestore;

  CashService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Records cash in or cash out transactions and updates drawer balances.
  Future<void> recordCashTransaction({
    required String cashAccountId,
    required double amount,
    required bool isCashIn,
    required String reason,
    required String performedBy,
  }) async {
    final txId = 'CASH_TX_${DateTime.now().millisecondsSinceEpoch}';
    final cashRef = _firestore.collection('cash_accounts').doc(cashAccountId);

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(cashRef);
        double currentFloat = 0.0;
        if (doc.exists && doc.data() != null) {
          currentFloat = (doc.data()!['currentFloat'] as num?)?.toDouble() ?? 0.0;
        }

        final newFloat = isCashIn ? currentFloat + amount : currentFloat - amount;
        if (newFloat < 0) {
          throw Exception('Insufficient cash float in drawer. Available: $currentFloat, Requested: $amount');
        }

        tx.set(cashRef, {'currentFloat': newFloat}, SetOptions(merge: true));
        tx.set(_firestore.collection('cash_transactions').doc(txId), {
          'transactionId': txId,
          'cashAccountId': cashAccountId,
          'amount': amount,
          'type': isCashIn ? 'CASH_IN' : 'CASH_OUT',
          'reason': reason,
          'performedBy': performedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to record cash transaction: ${e.message}');
    }
  }

  /// Performs daily cash closing and reconciliation of physical float.
  Future<void> performDailyCashClosing({
    required String cashAccountId,
    required double countedPhysicalCash,
    required String closedBy,
  }) async {
    final closingId = 'CLOSE_${DateTime.now().millisecondsSinceEpoch}';
    final cashRef = _firestore.collection('cash_accounts').doc(cashAccountId);

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(cashRef);
        double systemFloat = 0.0;
        if (doc.exists && doc.data() != null) {
          systemFloat = (doc.data()!['currentFloat'] as num?)?.toDouble() ?? 0.0;
        }

        final variance = countedPhysicalCash - systemFloat;

        tx.set(_firestore.collection('daily_cash_closings').doc(closingId), {
          'closingId': closingId,
          'cashAccountId': cashAccountId,
          'systemFloat': systemFloat,
          'countedPhysicalCash': countedPhysicalCash,
          'variance': variance,
          'closedBy': closedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to perform daily cash closing: ${e.message}');
    }
  }
}