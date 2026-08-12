// lib/features/hr/data/services/hr_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/employee_model.dart';
import '../../domain/models/payroll_model.dart';

/// Enterprise Human Resources, Attendance, and Payroll Management Service.
class HrService {
  final FirebaseFirestore _firestore;

  HrService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Registers or updates an employee profile.
  Future<void> saveEmployee(EmployeeModel employee) async {
    try {
      await _firestore.collection('employees').doc(employee.employeeId).set(
        employee.toJson(),
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      throw Exception('Failed to save employee profile: ${e.message}');
    }
  }

  /// Fetches all active employees.
  Future<List<EmployeeModel>> getEmployees() async {
    try {
      final snapshot = await _firestore.collection('employees').get();
      return snapshot.docs.map((doc) => EmployeeModel.fromJson(doc.data())).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to fetch employees: ${e.message}');
    }
  }

  /// Records daily employee attendance (Clock-in / Clock-out).
  Future<void> recordAttendance({
    required String employeeId,
    required String status, // Present, Absent, Late, Half-Day
    required String recordedBy,
  }) async {
    try {
      final attendanceId = 'ATT_${employeeId}_${DateTime.now().toIso8601String().substring(0, 10)}';
      await _firestore.collection('attendance_logs').doc(attendanceId).set({
        'attendanceId': attendanceId,
        'employeeId': employeeId,
        'date': DateTime.now().toIso8601String().substring(0, 10),
        'status': status,
        'recordedBy': recordedBy,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw Exception('Failed to record attendance: ${e.message}');
    }
  }

  /// Processes and saves monthly payroll for an employee.
  Future<void> processPayroll(PayrollModel payroll) async {
    try {
      await _firestore.collection('payrolls').doc(payroll.payrollId).set(payroll.toJson());
    } on FirebaseException catch (e) {
      throw Exception('Failed to process payroll: ${e.message}');
    }
  }

  /// Retrieves monthly payroll records.
  Future<List<PayrollModel>> getPayrolls() async {
    try {
      final snapshot = await _firestore.collection('payrolls').orderBy('processedDate', descending: true).get();
      return snapshot.docs.map((doc) => PayrollModel.fromJson(doc.data())).toList();
    } on FirebaseException catch (e) {
      throw Exception('Failed to fetch payroll records: ${e.message}');
    }
  }
}