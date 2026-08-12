// lib/features/finance/domain/repositories/finance_repository.dart

import '../models/transaction_model.dart';

/// Abstract Enterprise Repository contract for Finance, Ledger, and Transactions.
abstract class FinanceRepository {
  Future<void> createTransaction(TransactionModel transaction);

  Future<void> updateTransaction(TransactionModel transaction);

  Future<void> deleteTransaction(String transactionId, String deletedBy);

  Future<void> reverseTransaction(String transactionId, String reversedBy, String reason);

  Future<TransactionModel?> getTransactionById(String transactionId);

  Future<List<TransactionModel>> searchTransactions(String query);

  Future<List<TransactionModel>> filterTransactions({
    String? accountId,
    String? transactionType,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<List<TransactionModel>> getSortedTransactions({
    bool descending = true,
  });

  Future<List<TransactionModel>> getPaginatedTransactions({
    required int limit,
    required int offset,
  });

  Future<void> softDeleteTransaction(String transactionId, String deletedBy);
}