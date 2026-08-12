// lib/features/customers/domain/models/customer_credit_model.dart

import 'package:equatable/equatable.dart';

/// Enterprise model for managing customer credit and outstanding balances.
/// Ready for future finance and accounting integrations.
class CustomerCreditModel extends Equatable {
  final String customerId;
  final double creditLimit;
  final double outstandingBalance;
  final int creditPeriodDays;
  final bool isCreditLocked; // Locks purchasing if outstanding is overdue or limit exceeded
  final DateTime updatedDate;

  const CustomerCreditModel({
    required this.customerId,
    this.creditLimit = 0.0,
    this.outstandingBalance = 0.0,
    this.creditPeriodDays = 0,
    this.isCreditLocked = false,
    required this.updatedDate,
  });

  /// Dynamically computes the available credit.
  double get availableCredit => (creditLimit - outstandingBalance) > 0
      ? (creditLimit - outstandingBalance)
      : 0.0;

  CustomerCreditModel copyWith({
    String? customerId,
    double? creditLimit,
    double? outstandingBalance,
    int? creditPeriodDays,
    bool? isCreditLocked,
    DateTime? updatedDate,
  }) {
    return CustomerCreditModel(
      customerId: customerId ?? this.customerId,
      creditLimit: creditLimit ?? this.creditLimit,
      outstandingBalance: outstandingBalance ?? this.outstandingBalance,
      creditPeriodDays: creditPeriodDays ?? this.creditPeriodDays,
      isCreditLocked: isCreditLocked ?? this.isCreditLocked,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'creditLimit': creditLimit,
      'outstandingBalance': outstandingBalance,
      'creditPeriodDays': creditPeriodDays,
      'isCreditLocked': isCreditLocked,
      'updatedDate': updatedDate.toIso8601String(),
    };
  }

  factory CustomerCreditModel.fromJson(Map<String, dynamic> json) {
    return CustomerCreditModel(
      customerId: json['customerId'] as String? ?? '',
      creditLimit: (json['creditLimit'] as num?)?.toDouble() ?? 0.0,
      outstandingBalance: (json['outstandingBalance'] as num?)?.toDouble() ?? 0.0,
      creditPeriodDays: json['creditPeriodDays'] as int? ?? 0,
      isCreditLocked: json['isCreditLocked'] as bool? ?? false,
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    customerId,
    creditLimit,
    outstandingBalance,
    creditPeriodDays,
    isCreditLocked,
    updatedDate,
  ];
}