// lib/features/finance/domain/validators/finance_validator.dart

import '../models/transaction_model.dart';
import '../models/account_model.dart';
import '../exceptions/finance_exception.dart';

/// Enterprise Business Logic Validator for Financial Transactions and Accounts.
class FinanceValidator {
  const FinanceValidator._();

  static void validateTransaction(TransactionModel transaction) {
    final List<String> errors = [];

    if (transaction.transactionId.trim().isEmpty) {
      errors.add('Transaction ID cannot be empty.');
    }

    if (transaction.voucherNumber.trim().isEmpty) {
      errors.add('Voucher number is required.');
    }

    if (transaction.debitAccountId.trim().isEmpty) {
      errors.add('Debit account ID is required.');
    }

    if (transaction.creditAccountId.trim().isEmpty) {
      errors.add('Credit account ID is required.');
    }

    if (transaction.debitAccountId == transaction.creditAccountId) {
      errors.add('Debit and credit accounts cannot be identical.');
    }

    if (transaction.amount <= 0) {
      errors.add('Transaction amount must be greater than zero.');
    }

    if (transaction.transactionType.trim().isEmpty) {
      errors.add('Transaction type is required.');
    }

    if (errors.isNotEmpty) {
      throw FinanceValidationException(
        'Transaction validation failed.',
        details: errors,
      );
    }
  }

  static void validateAccount(AccountModel account) {
    final List<String> errors = [];

    if (account.accountId.trim().isEmpty) {
      errors.add('Account ID cannot be empty.');
    }

    if (account.accountCode.trim().isEmpty) {
      errors.add('Account code is required.');
    }

    if (account.accountName.trim().isEmpty) {
      errors.add('Account name is required.');
    }

    if (errors.isNotEmpty) {
      throw FinanceValidationException(
        'Account validation failed.',
        details: errors,
      );
    }
  }
}