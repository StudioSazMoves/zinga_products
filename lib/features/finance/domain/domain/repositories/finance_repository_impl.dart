// lib/features/finance/data/repositories/finance_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/transaction_model.dart';
import '../../domain/repositories/finance_repository.dart';
import '../../domain/validators/finance_validator.dart';
import '../../domain/exceptions/finance_exception.dart';

/// Enterprise Implementation of FinanceRepository with Offline Ready caching,
/// Firestore Transactions, Soft Delete, Audit Trails, and Advanced Filtering.
class FinanceRepositoryImpl implements FinanceRepository {
  final FirebaseFirestore _firestore;

  FinanceRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> createTransaction(TransactionModel transaction) async {
    FinanceValidator.validateTransaction(transaction);
    final txRef = _firestore.collection('financial_transactions').doc(transaction.transactionId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_FIN_${transaction.transactionId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        tx.set(txRef, transaction.toJson());
        tx.set(auditRef, {
          'entityId': transaction.transactionId,
          'entityType': 'TRANSACTION',
          'action': 'CREATED',
          'performedBy': transaction.createdBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw FinanceSyncException('Failed to create financial transaction: ${e.message}');
    }
  }

  @override
  Future<void> updateTransaction(TransactionModel transaction) async {
    FinanceValidator.validateTransaction(transaction);
    final txRef = _firestore.collection('financial_transactions').doc(transaction.transactionId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_FIN_${transaction.transactionId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(txRef);
        if (!doc.exists) {
          throw FinanceNotFoundException('Transaction with ID ${transaction.transactionId} not found.');
        }

        tx.update(txRef, transaction.toJson());
        tx.set(auditRef, {
          'entityId': transaction.transactionId,
          'entityType': 'TRANSACTION',
          'action': 'UPDATED',
          'performedBy': transaction.createdBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw FinanceSyncException('Failed to update financial transaction: ${e.message}');
    }
  }

  @override
  Future<void> deleteTransaction(String transactionId, String deletedBy) async {
    await softDeleteTransaction(transactionId, deletedBy);
  }

  @override
  Future<void> reverseTransaction(String transactionId, String reversedBy, String reason) async {
    final txRef = _firestore.collection('financial_transactions').doc(transactionId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_FIN_REV_${transactionId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(txRef);
        if (!doc.exists || doc.data() == null) {
          throw FinanceNotFoundException('Transaction with ID $transactionId not found.');
        }

        final original = TransactionModel.fromJson(doc.data()!);

        // Create compensating reversal transaction
        final reversalId = 'REV_${DateTime.now().millisecondsSinceEpoch}';
        final reversalRef = _firestore.collection('financial_transactions').doc(reversalId);

        final reversalModel = TransactionModel(
          transactionId: reversalId,
          voucherNumber: 'REV-${original.voucherNumber}',
          debitAccountId: original.creditAccountId, // Swapped for reversal
          creditAccountId: original.debitAccountId, // Swapped for reversal
          amount: original.amount,
          currency: original.currency,
          transactionDate: DateTime.now(),
          description: 'Reversal of ${original.voucherNumber}. Reason: $reason',
          referenceId: original.transactionId,
          transactionType: 'Reversal',
          createdBy: reversedBy,
          createdDate: DateTime.now(),
        );

        tx.set(reversalRef, reversalModel.toJson());
        tx.update(txRef, {'description': '${original.description} [REVERSED]'});
        tx.set(auditRef, {
          'entityId': transactionId,
          'entityType': 'TRANSACTION',
          'action': 'REVERSED',
          'performedBy': reversedBy,
          'notes': reason,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw FinanceSyncException('Failed to reverse transaction: ${e.message}');
    }
  }

  @override
  Future<TransactionModel?> getTransactionById(String transactionId) async {
    try {
      final doc = await _firestore.collection('financial_transactions').doc(transactionId).get(
        const GetOptions(source: Source.serverAndCache),
      );
      if (!doc.exists || doc.data() == null) return null;
      return TransactionModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      throw FinanceSyncException('Failed to fetch transaction by ID: ${e.message}');
    }
  }

  @override
  Future<List<TransactionModel>> searchTransactions(String query) async {
    try {
      final snapshot = await _firestore
          .collection('financial_transactions')
          .orderBy('voucherNumber')
          .startAt([query])
          .endAt(['$query\uf8ff'])
          .get(const GetOptions(source: Source.serverAndCache));

      return snapshot.docs
          .map((doc) => TransactionModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw FinanceSyncException('Failed to search transactions: $e');
    }
  }

  @override
  Future<List<TransactionModel>> filterTransactions({
    String? accountId,
    String? transactionType,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('financial_transactions');

      if (transactionType != null) {
        query = query.where('transactionType', isEqualTo: transactionType);
      }
      if (startDate != null) {
        query = query.where('transactionDate', isGreaterThanOrEqualTo: startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.where('transactionDate', isLessThanOrEqualTo: endDate.toIso8601String());
      }

      final snapshot = await query.get(const GetOptions(source: Source.serverAndCache));

      var list = snapshot.docs
          .map((doc) => TransactionModel.fromJson(doc.data()))
          .toList();

      if (accountId != null) {
        list = list.where((t) => t.debitAccountId == accountId || t.creditAccountId == accountId).toList();
      }

      return list;
    } catch (e) {
      throw FinanceSyncException('Failed to filter transactions: $e');
    }
  }

  @override
  Future<List<TransactionModel>> getSortedTransactions({bool descending = true}) async {
    try {
      final snapshot = await _firestore
          .collection('financial_transactions')
          .orderBy('transactionDate', descending: descending)
          .get(const GetOptions(source: Source.serverAndCache));

      return snapshot.docs
          .map((doc) => TransactionModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw FinanceSyncException('Failed to fetch sorted transactions: $e');
    }
  }

  @override
  Future<List<TransactionModel>> getPaginatedTransactions({
    required int limit,
    required int offset,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('financial_transactions')
          .orderBy('transactionDate', descending: true)
          .limit(limit)
          .get(const GetOptions(source: Source.serverAndCache));

      return snapshot.docs
          .map((doc) => TransactionModel.fromJson(doc.data()))
          .skip(offset)
          .toList();
    } catch (e) {
      throw FinanceSyncException('Failed to fetch paginated transactions: $e');
    }
  }

  @override
  Future<void> softDeleteTransaction(String transactionId, String deletedBy) async {
    final txRef = _firestore.collection('financial_transactions').doc(transactionId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_FIN_DEL_${transactionId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(txRef);
        if (!doc.exists || doc.data() == null) {
          throw FinanceNotFoundException('Transaction with ID $transactionId not found.');
        }

        tx.update(txRef, {
          'transactionType': 'Deleted',
          'description': '[SOFT DELETED BY $deletedBy]',
        });
        tx.set(auditRef, {
          'entityId': transactionId,
          'entityType': 'TRANSACTION',
          'action': 'SOFT_DELETED',
          'performedBy': deletedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw FinanceSyncException('Failed to soft delete transaction: ${e.message}');
    }
  }
}