// lib/features/hr/domain/models/payroll_model.dart

import 'package:equatable/equatable.dart';

/// Represents monthly payroll and salary disbursement calculations.
class PayrollModel extends Equatable {
  final String payrollId;
  final String employeeId;
  final String employeeName;
  final String monthYear; // e.g., '2026-04'
  final double basicSalary;
  final double allowances;
  final double deductions; // EPF/ETF or loans
  final double netSalary;
  final String status; // Draft, Approved, Paid
  final DateTime processedDate;

  const PayrollModel({
    required this.payrollId,
    required this.employeeId,
    required this.employeeName,
    required this.monthYear,
    required this.basicSalary,
    required this.allowances,
    required this.deductions,
    required this.netSalary,
    required this.status,
    required this.processedDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'payrollId': payrollId,
      'employeeId': employeeId,
      'employeeName': employeeName,
      'monthYear': monthYear,
      'basicSalary': basicSalary,
      'allowances': allowances,
      'deductions': deductions,
      'netSalary': netSalary,
      'status': status,
      'processedDate': processedDate.toIso8601String(),
    };
  }

  factory PayrollModel.fromJson(Map<String, dynamic> json) {
    return PayrollModel(
      payrollId: json['payrollId'] as String? ?? '',
      employeeId: json['employeeId'] as String? ?? '',
      employeeName: json['employeeName'] as String? ?? '',
      monthYear: json['monthYear'] as String? ?? '',
      basicSalary: (json['basicSalary'] as num?)?.toDouble() ?? 0.0,
      allowances: (json['allowances'] as num?)?.toDouble() ?? 0.0,
      deductions: (json['deductions'] as num?)?.toDouble() ?? 0.0,
      netSalary: (json['netSalary'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'Draft',
      processedDate: json['processedDate'] != null ? DateTime.parse(json['processedDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    payrollId,
    employeeId,
    employeeName,
    monthYear,
    basicSalary,
    allowances,
    deductions,
    netSalary,
    status,
    processedDate,
  ];
}