// lib/features/finance/domain/models/transaction_model.dart

import 'package:equatable/equatable.dart';

/// Represents financial journal entries, receipts, payments, and ledger transactions.
class TransactionModel extends Equatable {
  final String transactionId;
  final String voucherNumber;
  final String debitAccountId;
  final String creditAccountId;
  final double amount;
  final String currency;
  final DateTime transactionDate;
  final String description;
  final String referenceId; // e.g., Sale ID, Purchase Order ID, Expense ID
  final String transactionType; // e.g., Journal, Receipt, Payment, Transfer
  final String createdBy;
  final DateTime createdDate;

  const TransactionModel({
    required this.transactionId,
    required this.voucherNumber,
    required this.debitAccountId,
    required this.creditAccountId,
    required this.amount,
    this.currency = 'LKR',
    required this.transactionDate,
    this.description = '',
    this.referenceId = '',
    required this.transactionType,
    required this.createdBy,
    required this.createdDate,
  });

  TransactionModel copyWith({
    String? transactionId,
    String? voucherNumber,
    String? debitAccountId,
    String? creditAccountId,
    double? amount,
    String? currency,
    DateTime? transactionDate,
    String? description,
    String? referenceId,
    String? transactionType,
    String? createdBy,
    DateTime? createdDate,
  }) {
    return TransactionModel(
      transactionId: transactionId ?? this.transactionId,
      voucherNumber: voucherNumber ?? this.voucherNumber,
      debitAccountId: debitAccountId ?? this.debitAccountId,
      creditAccountId: creditAccountId ?? this.creditAccountId,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      transactionDate: transactionDate ?? this.transactionDate,
      description: description ?? this.description,
      referenceId: referenceId ?? this.referenceId,
      transactionType: transactionType ?? this.transactionType,
      createdBy: createdBy ?? this.createdBy,
      createdDate: createdDate ?? this.createdDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'voucherNumber': voucherNumber,
      'debitAccountId': debitAccountId,
      'creditAccountId': creditAccountId,
      'amount': amount,
      'currency': currency,
      'transactionDate': transactionDate.toIso8601String(),
      'description': description,
      'referenceId': referenceId,
      'transactionType': transactionType,
      'createdBy': createdBy,
      'createdDate': createdDate.toIso8601String(),
    };
  }

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      transactionId: json['transactionId'] as String? ?? '',
      voucherNumber: json['voucherNumber'] as String? ?? '',
      debitAccountId: json['debitAccountId'] as String? ?? '',
      creditAccountId: json['creditAccountId'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'LKR',
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'] as String)
          : DateTime.now(),
      description: json['description'] as String? ?? '',
      referenceId: json['referenceId'] as String? ?? '',
      transactionType: json['transactionType'] as String? ?? 'Journal',
      createdBy: json['createdBy'] as String? ?? '',
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    transactionId,
    voucherNumber,
    debitAccountId,
    creditAccountId,
    amount,
    currency,
    transactionDate,
    description,
    referenceId,
    transactionType,
    createdBy,
    createdDate,
  ];
}