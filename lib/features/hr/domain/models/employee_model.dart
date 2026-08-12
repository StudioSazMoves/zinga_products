// lib/features/hr/domain/models/employee_model.dart

import 'package:equatable/equatable.dart';

/// Represents enterprise employees for HR, attendance, and payroll management.
class EmployeeModel extends Equatable {
  final String employeeId;
  final String fullName;
  final String designation; // e.g., Production Supervisor, Quality Chemist, Cashier
  final String department; // e.g., Manufacturing, Warehouse, Sales, Administration
  final String phone;
  final String email;
  final double basicSalary;
  final double allowance;
  final bool isActive;
  final DateTime joinedDate;

  const EmployeeModel({
    required this.employeeId,
    required this.fullName,
    required this.designation,
    required this.department,
    required this.phone,
    required this.email,
    required this.basicSalary,
    this.allowance = 0.0,
    this.isActive = true,
    required this.joinedDate,
  });

  double get grossSalary => basicSalary + allowance;

  Map<String, dynamic> toJson() {
    return {
      'employeeId': employeeId,
      'fullName': fullName,
      'designation': designation,
      'department': department,
      'phone': phone,
      'email': email,
      'basicSalary': basicSalary,
      'allowance': allowance,
      'isActive': isActive,
      'joinedDate': joinedDate.toIso8601String(),
    };
  }

  factory EmployeeModel.fromJson(Map<String, dynamic> json) {
    return EmployeeModel(
      employeeId: json['employeeId'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      designation: json['designation'] as String? ?? '',
      department: json['department'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      basicSalary: (json['basicSalary'] as num?)?.toDouble() ?? 0.0,
      allowance: (json['allowance'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] as bool? ?? true,
      joinedDate: json['joinedDate'] != null ? DateTime.parse(json['joinedDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    employeeId,
    fullName,
    designation,
    department,
    phone,
    email,
    basicSalary,
    allowance,
    isActive,
    joinedDate,
  ];
}