// lib/features/finance/data/services/bank_reconciliation_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Bank Reconciliation Service matching bank statements with ledger transactions.
class BankReconciliationService {
  final FirebaseFirestore _firestore;

  BankReconciliationService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Reconciles bank statement closing balance with book balance.
  Future<void> performReconciliation({
    required String bankAccountId,
    required double statementClosingBalance,
    required double bookBalance,
    required List<String> clearedTransactionIds,
    required String reconciledBy,
  }) async {
    final reconciliationId = 'REC_${DateTime.now().millisecondsSinceEpoch}';
    final discrepancy = statementClosingBalance - bookBalance;

    try {
      await _firestore.collection('bank_reconciliations').doc(reconciliationId).set({
        'reconciliationId': reconciliationId,
        'bankAccountId': bankAccountId,
        'statementClosingBalance': statementClosingBalance,
        'bookBalance': bookBalance,
        'discrepancy': discrepancy,
        'clearedTransactionIds': clearedTransactionIds,
        'status': discrepancy == 0 ? 'RECONCILED' : 'DISCREPANCY_NOTED',
        'reconciledBy': reconciledBy,
        'timestamp': DateTime.now().toIso8601String(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Bank reconciliation failed: ${e.message}');
    }
  }
}