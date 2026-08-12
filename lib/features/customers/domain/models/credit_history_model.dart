// lib/features/customers/domain/models/credit_history_model.dart

import 'package:equatable/equatable.dart';

/// Defines the types of financial transactions affecting customer credit.
enum CreditTransactionType { invoice, payment, refund, adjustment }

/// Enterprise model for tracking every change in a customer's credit balance.
/// Designed to seamlessly integrate with Future Finance/Accounting APIs.
class CreditHistoryModel extends Equatable {
  final String transactionId;
  final String customerId;
  final CreditTransactionType transactionType;
  final double amount;
  final String? referenceId; // External reference e.g., Invoice No, Receipt No
  final String? notes;
  final String processedBy;
  final DateTime transactionDate;

  const CreditHistoryModel({
    required this.transactionId,
    required this.customerId,
    required this.transactionType,
    required this.amount,
    this.referenceId,
    this.notes,
    required this.processedBy,
    required this.transactionDate,
  });

  CreditHistoryModel copyWith({
    String? transactionId,
    String? customerId,
    CreditTransactionType? transactionType,
    double? amount,
    String? referenceId,
    String? notes,
    String? processedBy,
    DateTime? transactionDate,
  }) {
    return CreditHistoryModel(
      transactionId: transactionId ?? this.transactionId,
      customerId: customerId ?? this.customerId,
      transactionType: transactionType ?? this.transactionType,
      amount: amount ?? this.amount,
      referenceId: referenceId ?? this.referenceId,
      notes: notes ?? this.notes,
      processedBy: processedBy ?? this.processedBy,
      transactionDate: transactionDate ?? this.transactionDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transactionId': transactionId,
      'customerId': customerId,
      'transactionType': transactionType.name,
      'amount': amount,
      'referenceId': referenceId,
      'notes': notes,
      'processedBy': processedBy,
      'transactionDate': transactionDate.toIso8601String(),
    };
  }

  factory CreditHistoryModel.fromJson(Map<String, dynamic> json) {
    return CreditHistoryModel(
      transactionId: json['transactionId'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      transactionType: CreditTransactionType.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['transactionType'] as String?)?.toLowerCase(),
        orElse: () => CreditTransactionType.adjustment,
      ),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      referenceId: json['referenceId'] as String?,
      notes: json['notes'] as String?,
      processedBy: json['processedBy'] as String? ?? 'System',
      transactionDate: json['transactionDate'] != null
          ? DateTime.parse(json['transactionDate'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    transactionId,
    customerId,
    transactionType,
    amount,
    referenceId,
    notes,
    processedBy,
    transactionDate,
  ];
}