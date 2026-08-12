// lib/features/finance/domain/models/cash_account_model.dart

import 'package:equatable/equatable.dart';

/// Represents physical cash drawers, petty cash registers, or branch cash repositories.
class CashAccountModel extends Equatable {
  final String cashAccountId;
  final String accountId; // Links to master AccountModel
  final String cashRegisterName;
  final String branchId;
  final String custodianName;
  final double currentFloat;
  final String status;
  final DateTime lastReconciledDate;

  const CashAccountModel({
    required this.cashAccountId,
    required this.accountId,
    required this.cashRegisterName,
    required this.branchId,
    required this.custodianName,
    this.currentFloat = 0.0,
    this.status = 'Active',
    required this.lastReconciledDate,
  });

  CashAccountModel copyWith({
    String? cashAccountId,
    String? accountId,
    String? cashRegisterName,
    String? branchId,
    String? custodianName,
    double? currentFloat,
    String? status,
    DateTime? lastReconciledDate,
  }) {
    return CashAccountModel(
      cashAccountId: cashAccountId ?? this.cashAccountId,
      accountId: accountId ?? this.accountId,
      cashRegisterName: cashRegisterName ?? this.cashRegisterName,
      branchId: branchId ?? this.branchId,
      custodianName: custodianName ?? this.custodianName,
      currentFloat: currentFloat ?? this.currentFloat,
      status: status ?? this.status,
      lastReconciledDate: lastReconciledDate ?? this.lastReconciledDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cashAccountId': cashAccountId,
      'accountId': accountId,
      'cashRegisterName': cashRegisterName,
      'branchId': branchId,
      'custodianName': custodianName,
      'currentFloat': currentFloat,
      'status': status,
      'lastReconciledDate': lastReconciledDate.toIso8601String(),
    };
  }

  factory CashAccountModel.fromJson(Map<String, dynamic> json) {
    return CashAccountModel(
      cashAccountId: json['cashAccountId'] as String? ?? '',
      accountId: json['accountId'] as String? ?? '',
      cashRegisterName: json['cashRegisterName'] as String? ?? '',
      branchId: json['branchId'] as String? ?? '',
      custodianName: json['custodianName'] as String? ?? '',
      currentFloat: (json['currentFloat'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Active',
      lastReconciledDate: json['lastReconciledDate'] != null
          ? DateTime.parse(json['lastReconciledDate'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    cashAccountId,
    accountId,
    cashRegisterName,
    branchId,
    custodianName,
    currentFloat,
    status,
    lastReconciledDate,
  ];
}