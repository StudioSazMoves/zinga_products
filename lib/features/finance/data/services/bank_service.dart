// lib/features/finance/data/services/bank_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

/// Enterprise Bank Service handling deposits, withdrawals, and inter-bank transfers.
class BankService {
  final FirebaseFirestore _firestore;

  BankService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Deposits funds into a corporate bank account.
  Future<void> deposit({
    required String bankAccountId,
    required double amount,
    required String referenceNumber,
    required String performedBy,
  }) async {
    final bankRef = _firestore.collection('bank_accounts').doc(bankAccountId);
    final txId = 'BANK_DEP_${DateTime.now().millisecondsSinceEpoch}';

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(bankRef);
        double balance = 0.0;
        if (doc.exists && doc.data() != null) {
          balance = (doc.data()!['currentBalance'] as num?)?.toDouble() ?? 0.0;
        }

        tx.set(bankRef, {'currentBalance': balance + amount}, SetOptions(merge: true));
        tx.set(_firestore.collection('bank_transactions').doc(txId), {
          'transactionId': txId,
          'bankAccountId': bankAccountId,
          'type': 'DEPOSIT',
          'amount': amount,
          'referenceNumber': referenceNumber,
          'performedBy': performedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw Exception('Bank deposit failed: ${e.message}');
    }
  }

  /// Withdraws funds from a corporate bank account.
  Future<void> withdraw({
    required String bankAccountId,
    required double amount,
    required String referenceNumber,
    required String performedBy,
  }) async {
    final bankRef = _firestore.collection('bank_accounts').doc(bankAccountId);
    final txId = 'BANK_WIT_${DateTime.now().millisecondsSinceEpoch}';

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(bankRef);
        double balance = 0.0;
        if (doc.exists && doc.data() != null) {
          balance = (doc.data()!['currentBalance'] as num?)?.toDouble() ?? 0.0;
        }

        if (balance < amount) {
          throw Exception('Insufficient bank balance. Available: $balance, Requested: $amount');
        }

        tx.set(bankRef, {'currentBalance': balance - amount}, SetOptions(merge: true));
        tx.set(_firestore.collection('bank_transactions').doc(txId), {
          'transactionId': txId,
          'bankAccountId': bankAccountId,
          'type': 'WITHDRAWAL',
          'amount': amount,
          'referenceNumber': referenceNumber,
          'performedBy': performedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw Exception('Bank withdrawal failed: ${e.message}');
    }
  }

  /// Transfers funds between two corporate bank accounts atomically.
  Future<void> transferFunds({
    required String sourceBankAccountId,
    required String destinationBankAccountId,
    required double amount,
    required String performedBy,
  }) async {
    if (sourceBankAccountId == destinationBankAccountId) {
      throw Exception('Source and destination bank accounts cannot be identical.');
    }

    final sourceRef = _firestore.collection('bank_accounts').doc(sourceBankAccountId);
    final destRef = _firestore.collection('bank_accounts').doc(destinationBankAccountId);
    final txId = 'BANK_TRF_${DateTime.now().millisecondsSinceEpoch}';

    try {
      await _firestore.runTransaction((tx) async {
        final sourceDoc = await tx.get(sourceRef);
        final destDoc = await tx.get(destRef);

        double sourceBal = (sourceDoc.data()?['currentBalance'] as num?)?.toDouble() ?? 0.0;
        double destBal = (destDoc.data()?['currentBalance'] as num?)?.toDouble() ?? 0.0;

        if (sourceBal < amount) {
          throw Exception('Insufficient funds in source bank account for transfer.');
        }

        tx.set(sourceRef, {'currentBalance': sourceBal - amount}, SetOptions(merge: true));
        tx.set(destRef, {'currentBalance': destBal + amount}, SetOptions(merge: true));

        tx.set(_firestore.collection('bank_transactions').doc(txId), {
          'transactionId': txId,
          'type': 'TRANSFER',
          'sourceAccountId': sourceBankAccountId,
          'destinationAccountId': destinationBankAccountId,
          'amount': amount,
          'performedBy': performedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw Exception('Bank transfer failed: ${e.message}');
    }
  }
}