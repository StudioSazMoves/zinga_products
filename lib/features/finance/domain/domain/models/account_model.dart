// lib/features/finance/domain/models/account_model.dart

import 'package:equatable/equatable.dart';
import 'finance_constants.dart';

/// Represents accounting classification types within the enterprise ledger.
enum AccountType {
  cash,
  bank,
  income,
  expense,
  asset,
  liability,
  equity;

  String toJson() => name;

  static AccountType fromJson(String json) {
    return AccountType.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => AccountType.asset,
    );
  }
}

/// Master Enterprise Chart of Accounts Model for ZINGA PRODUCTS Herbal Manufacturing ERP.
class AccountModel extends Equatable {
  final String accountId;
  final String accountCode;
  final String accountName;
  final AccountType accountType;
  final String? parentAccountId;
  final double openingBalance;
  final double currentBalance;
  final String currency;
  final String status; // e.g., Active, Inactive, Suspended
  final String createdBy;
  final String? updatedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const AccountModel({
    required this.accountId,
    required this.accountCode,
    required this.accountName,
    required this.accountType,
    this.parentAccountId,
    this.openingBalance = 0.0,
    this.currentBalance = 0.0,
    this.currency = FinanceConstants.defaultCurrency,
    this.status = FinanceConstants.defaultAccountStatus,
    required this.createdBy,
    this.updatedBy,
    required this.createdDate,
    this.updatedDate,
  });

  AccountModel copyWith({
    String? accountId,
    String? accountCode,
    String? accountName,
    AccountType? accountType,
    String? parentAccountId,
    double? openingBalance,
    double? currentBalance,
    String? currency,
    String? status,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return AccountModel(
      accountId: accountId ?? this.accountId,
      accountCode: accountCode ?? this.accountCode,
      accountName: accountName ?? this.accountName,
      accountType: accountType ?? this.accountType,
      parentAccountId: parentAccountId ?? this.parentAccountId,
      openingBalance: openingBalance ?? this.openingBalance,
      currentBalance: currentBalance ?? this.currentBalance,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'accountCode': accountCode,
      'accountName': accountName,
      'accountType': accountType.toJson(),
      'parentAccountId': parentAccountId,
      'openingBalance': openingBalance,
      'currentBalance': currentBalance,
      'currency': currency,
      'status': status,
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      accountId: json['accountId'] as String? ?? '',
      accountCode: json['accountCode'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
      accountType: json['accountType'] != null
          ? AccountType.fromJson(json['accountType'] as String)
          : AccountType.asset,
      parentAccountId: json['parentAccountId'] as String?,
      openingBalance: (json['openingBalance'] as num?)?.toDouble() ?? 0.0,
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? FinanceConstants.defaultCurrency,
      status: json['status'] as String? ?? FinanceConstants.defaultAccountStatus,
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String?,
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'] as String)
          : DateTime.now(),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    accountId,
    accountCode,
    accountName,
    accountType,
    parentAccountId,
    openingBalance,
    currentBalance,
    currency,
    status,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}