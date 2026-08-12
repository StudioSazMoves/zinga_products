// lib/features/finance/domain/models/bank_account_model.dart

import 'package:equatable/equatable.dart';

/// Represents corporate commercial banking accounts associated with the enterprise.
class BankAccountModel extends Equatable {
  final String bankAccountId;
  final String accountId; // Links to master AccountModel
  final String bankName;
  final String branchName;
  final String accountNumber;
  final String swiftCode;
  final String accountHolderName;
  final double currentBalance;
  final String currency;
  final String status;

  const BankAccountModel({
    required this.bankAccountId,
    required this.accountId,
    required this.bankName,
    required this.branchName,
    required this.accountNumber,
    this.swiftCode = '',
    required this.accountHolderName,
    this.currentBalance = 0.0,
    this.currency = 'LKR',
    this.status = 'Active',
  });

  BankAccountModel copyWith({
    String? bankAccountId,
    String? accountId,
    String? bankName,
    String? branchName,
    String? accountNumber,
    String? swiftCode,
    String? accountHolderName,
    double? currentBalance,
    String? currency,
    String? status,
  }) {
    return BankAccountModel(
      bankAccountId: bankAccountId ?? this.bankAccountId,
      accountId: accountId ?? this.accountId,
      bankName: bankName ?? this.bankName,
      branchName: branchName ?? this.branchName,
      accountNumber: accountNumber ?? this.accountNumber,
      swiftCode: swiftCode ?? this.swiftCode,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      currentBalance: currentBalance ?? this.currentBalance,
      currency: currency ?? this.currency,
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bankAccountId': bankAccountId,
      'accountId': accountId,
      'bankName': bankName,
      'branchName': branchName,
      'accountNumber': accountNumber,
      'swiftCode': swiftCode,
      'accountHolderName': accountHolderName,
      'currentBalance': currentBalance,
      'currency': currency,
      'status': status,
    };
  }

  factory BankAccountModel.fromJson(Map<String, dynamic> json) {
    return BankAccountModel(
      bankAccountId: json['bankAccountId'] as String? ?? '',
      accountId: json['accountId'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      branchName: json['branchName'] as String? ?? '',
      accountNumber: json['accountNumber'] as String? ?? '',
      swiftCode: json['swiftCode'] as String? ?? '',
      accountHolderName: json['accountHolderName'] as String? ?? '',
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'LKR',
      status: json['status'] as String? ?? 'Active',
    );
  }

  @override
  List<Object?> get props => [
    bankAccountId,
    accountId,
    bankName,
    branchName,
    accountNumber,
    swiftCode,
    accountHolderName,
    currentBalance,
    currency,
    status,
  ];
}