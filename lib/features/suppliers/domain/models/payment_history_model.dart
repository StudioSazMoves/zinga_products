// lib/features/suppliers/domain/models/payment_history_model.dart

import 'package:equatable/equatable.dart';

enum PaymentLedgerType { debit, credit, adjustment }

/// Tracks chronological ledger entries for supplier accounts payable.
class PaymentHistoryModel extends Equatable {
  final String ledgerId;
  final String supplierId;
  final PaymentLedgerType ledgerType;
  final double amount;
  final String description;
  final String referenceId; // PO ID or Payment ID
  final DateTime timestamp;

  const PaymentHistoryModel({
    required this.ledgerId,
    required this.supplierId,
    required this.ledgerType,
    required this.amount,
    required this.description,
    required this.referenceId,
    required this.timestamp,
  });

  PaymentHistoryModel copyWith({
    String? ledgerId,
    String? supplierId,
    PaymentLedgerType? ledgerType,
    double? amount,
    String? description,
    String? referenceId,
    DateTime? timestamp,
  }) {
    return PaymentHistoryModel(
      ledgerId: ledgerId ?? this.ledgerId,
      supplierId: supplierId ?? this.supplierId,
      ledgerType: ledgerType ?? this.ledgerType,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      referenceId: referenceId ?? this.referenceId,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ledgerId': ledgerId,
      'supplierId': supplierId,
      'ledgerType': ledgerType.name,
      'amount': amount,
      'description': description,
      'referenceId': referenceId,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory PaymentHistoryModel.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryModel(
      ledgerId: json['ledgerId'] as String? ?? '',
      supplierId: json['supplierId'] as String? ?? '',
      ledgerType: PaymentLedgerType.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['ledgerType'] as String?)?.toLowerCase(),
        orElse: () => PaymentLedgerType.debit,
      ),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      description: json['description'] as String? ?? '',
      referenceId: json['referenceId'] as String? ?? '',
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    ledgerId,
    supplierId,
    ledgerType,
    amount,
    description,
    referenceId,
    timestamp,
  ];
}