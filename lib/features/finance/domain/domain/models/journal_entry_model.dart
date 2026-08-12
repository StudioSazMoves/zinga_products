// lib/features/finance/domain/models/journal_entry_model.dart

import 'package:equatable/equatable.dart';

/// Represents individual ledger lines within a master Journal Entry or Voucher.
class JournalLineModel extends Equatable {
  final String accountId;
  final String accountName;
  final double debit;
  final double credit;
  final String memo;

  const JournalLineModel({
    required this.accountId,
    required this.accountName,
    required this.debit,
    required this.credit,
    this.memo = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'accountId': accountId,
      'accountName': accountName,
      'debit': debit,
      'credit': credit,
      'memo': memo,
    };
  }

  factory JournalLineModel.fromJson(Map<String, dynamic> json) {
    return JournalLineModel(
      accountId: json['accountId'] as String? ?? '',
      accountName: json['accountName'] as String? ?? '',
      debit: (json['debit'] as num?)?.toDouble() ?? 0.0,
      credit: (json['credit'] as num?)?.toDouble() ?? 0.0,
      memo: json['memo'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [accountId, accountName, debit, credit, memo];
}

/// Master Enterprise Journal Entry Model supporting double-entry accounting compliance.
class JournalEntryModel extends Equatable {
  final String journalId;
  final String voucherNumber;
  final DateTime date;
  final List<JournalLineModel> lines;
  final String description;
  final String status; // Draft, Posted, Reversed
  final String createdBy;
  final DateTime createdDate;

  const JournalEntryModel({
    required this.journalId,
    required this.voucherNumber,
    required this.date,
    required this.lines,
    this.description = '',
    this.status = 'Posted',
    required this.createdBy,
    required this.createdDate,
  });

  bool get isBalanced {
    double totalDebit = lines.fold(0.0, (sum, line) => sum + line.debit);
    double totalCredit = lines.fold(0.0, (sum, line) => sum + line.credit);
    return (totalDebit - totalCredit).abs() < 0.001;
  }

  Map<String, dynamic> toJson() {
    return {
      'journalId': journalId,
      'voucherNumber': voucherNumber,
      'date': date.toIso8601String(),
      'lines': lines.map((l) => l.toJson()).toList(),
      'description': description,
      'status': status,
      'createdBy': createdBy,
      'createdDate': createdDate.toIso8601String(),
    };
  }

  factory JournalEntryModel.fromJson(Map<String, dynamic> json) {
    return JournalEntryModel(
      journalId: json['journalId'] as String? ?? '',
      voucherNumber: json['voucherNumber'] as String? ?? '',
      date: json['date'] != null ? DateTime.parse(json['date'] as String) : DateTime.now(),
      lines: (json['lines'] as List<dynamic>?)
          ?.map((l) => JournalLineModel.fromJson(l as Map<String, dynamic>))
          .toList() ??
          [],
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'Posted',
      createdBy: json['createdBy'] as String? ?? '',
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [journalId, voucherNumber, date, lines, description, status, createdBy, createdDate];
}