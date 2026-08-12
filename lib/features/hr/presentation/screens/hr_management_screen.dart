// lib/features/hr/presentation/screens/hr_management_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class HrManagementScreen extends StatefulWidget {
  const HrManagementScreen({super.key});

  @override
  State<HrManagementScreen> createState() => _HrManagementScreenState();
}

class _HrManagementScreenState extends State<HrManagementScreen> {
  final _formKey = GlobalKey<FormState>();

  // Employee Controllers
  final _nameController = TextEditingController();
  final _roleController = TextEditingController();
  final _phoneController = TextEditingController();
  final _basicSalaryController = TextEditingController();

  // Payroll Controllers
  final _daysWorkedController = TextEditingController();
  final _bonusController = TextEditingController();
  final _deductionsController = TextEditingController();

  bool _isSaving = false;

  // 🔴 1. Add / Edit Employee Popup
  void _showEmployeeDialog(bool isDark, Color primaryGold, {DocumentSnapshot? doc}) {
    if (doc != null) {
      final data = doc.data() as Map<String, dynamic>;
      _nameController.text = data['name'] ?? '';
      _roleController.text = data['role'] ?? '';
      _phoneController.text = data['phone'] ?? '';
      _basicSalaryController.text = (data['basicSalary'] ?? 0).toString();
    } else {
      _nameController.clear();
      _roleController.clear();
      _phoneController.clear();
      _basicSalaryController.clear();
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Text(doc == null ? 'Add Employee 👤' : 'Edit Employee ✏️', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: _nameController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Full Name', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter name' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _roleController,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(labelText: 'Job Role (e.g. Machine Operator)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                    validator: (value) => value!.isEmpty ? 'Enter role' : null,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Phone No', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          controller: _basicSalaryController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Basic Salary (Rs)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          validator: (value) => value!.isEmpty ? 'Enter basic salary' : null,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87),
            onPressed: () => _saveEmployee(doc?.id),
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                : const Text('Save Employee', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _saveEmployee(String? docId) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final empData = {
        'name': _nameController.text.trim(),
        'role': _roleController.text.trim(),
        'phone': _phoneController.text.trim(),
        'basicSalary': double.tryParse(_basicSalaryController.text.trim()) ?? 0.0,
      };

      if (docId == null) {
        empData['joinedAt'] = FieldValue.serverTimestamp();
        await FirebaseFirestore.instance.collection('employees').add(empData);
      } else {
        await FirebaseFirestore.instance.collection('employees').doc(docId).update(empData);
      }

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Employee Saved! ✅'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // 🔴 2. Smart Payroll Calculator Popup
  void _showPayrollDialog(bool isDark, Color primaryGold, String empId, String empName, double basicSalary) {
    _daysWorkedController.text = '30'; // Default to full month
    _bonusController.text = '0';
    _deductionsController.text = '0';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
            builder: (context, setStateDialog) {

              // 🔴 පඩිය ඔටෝ හැදෙන තැන (Calculation)
              double daysWorked = double.tryParse(_daysWorkedController.text) ?? 0.0;
              double bonus = double.tryParse(_bonusController.text) ?? 0.0;
              double deductions = double.tryParse(_deductionsController.text) ?? 0.0;

              double earnedSalary = (basicSalary / 30) * daysWorked;
              double netPay = earnedSalary + bonus - deductions;

              return AlertDialog(
                backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
                title: Text('Generate Payslip 💰', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                content: SizedBox(
                  width: 400,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Employee: $empName', style: TextStyle(color: primaryGold, fontWeight: FontWeight.bold, fontSize: 16)),
                        Text('Basic Salary: Rs. $basicSalary', style: const TextStyle(color: Colors.grey)),
                        const SizedBox(height: 24),

                        TextFormField(
                          controller: _daysWorkedController,
                          keyboardType: TextInputType.number,
                          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                          decoration: InputDecoration(labelText: 'Days Worked (Max 30)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                          onChanged: (val) => setStateDialog(() {}),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _bonusController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                                decoration: InputDecoration(labelText: 'Bonus/OT (Rs)', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                                onChanged: (val) => setStateDialog(() {}),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: TextFormField(
                                controller: _deductionsController,
                                keyboardType: TextInputType.number,
                                style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                                decoration: InputDecoration(labelText: 'Advances/Deductions', border: const OutlineInputBorder(), labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                                onChanged: (val) => setStateDialog(() {}),
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 32),

                        // Live Net Pay Preview
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.green.withAlpha(20), borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.green.withAlpha(50))),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Net Pay (To Hand):', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                              Text('Rs. ${netPay.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.green, fontSize: 18)),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                    onPressed: () => _processPayroll(empId, empName, basicSalary, daysWorked, bonus, deductions, netPay),
                    child: const Text('Issue Payslip', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            }
        );
      },
    );
  }

  Future<void> _processPayroll(String empId, String empName, double basicSalary, double daysWorked, double bonus, double deductions, double netPay) async {
    try {
      await FirebaseFirestore.instance.collection('payroll_records').add({
        'employeeId': empId,
        'employeeName': empName,
        'basicSalary': basicSalary,
        'daysWorked': daysWorked,
        'bonus': bonus,
        'deductions': deductions,
        'netPay': netPay,
        'month': DateFormat('MMMM yyyy').format(DateTime.now()),
        'datePaid': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payslip Issued Successfully! 💸'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error issuing payslip: $e'), backgroundColor: Colors.redAccent));
    }
  }

  Future<void> _deleteEmployee(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Employee? ⚠️'),
        content: const Text('Are you sure you want to remove this employee?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await FirebaseFirestore.instance.collection('employees').doc(docId).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final isMobile = MediaQuery.of(context).size.width < 900;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔴 Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('HR & Payroll 👥', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    Text('Manage staff details and calculate monthly salaries.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16)),
                  onPressed: () => _showEmployeeDialog(isDark, primaryGold),
                  icon: const Icon(Icons.person_add_rounded),
                  label: const Text('Add Employee', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),

            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 🔴 LEFT: Employees List
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text('Our Team', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: StreamBuilder<QuerySnapshot>(
                              stream: FirebaseFirestore.instance.collection('employees').orderBy('joinedAt', descending: true).snapshots(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No employees found.', style: TextStyle(color: Colors.grey)));

                                final employees = snapshot.data!.docs;

                                return ListView.separated(
                                  itemCount: employees.length,
                                  separatorBuilder: (context, index) => const Divider(),
                                  itemBuilder: (context, index) {
                                    final doc = employees[index];
                                    final data = doc.data() as Map<String, dynamic>;

                                    final String name = data['name'] ?? 'Unknown';
                                    final String role = data['role'] ?? 'Staff';
                                    final double basic = (data['basicSalary'] ?? 0.0).toDouble();

                                    return ListTile(
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      leading: CircleAvatar(backgroundColor: primaryGold.withAlpha(30), child: Icon(Icons.person, color: primaryGold)),
                                      title: Text(name, style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
                                      subtitle: Text('$role | Basic: Rs. $basic', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          ElevatedButton.icon(
                                            style: ElevatedButton.styleFrom(backgroundColor: Colors.green.withAlpha(20), foregroundColor: Colors.green, elevation: 0),
                                            onPressed: () => _showPayrollDialog(isDark, primaryGold, doc.id, name, basic),
                                            icon: const Icon(Icons.payments_rounded, size: 18),
                                            label: const Text('Pay'),
                                          ),
                                          const SizedBox(width: 8),
                                          IconButton(icon: const Icon(Icons.edit_rounded, color: Colors.blueAccent), onPressed: () => _showEmployeeDialog(isDark, primaryGold, doc: doc)),
                                          IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent), onPressed: () => _deleteEmployee(doc.id)),
                                        ],
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  if (!isMobile) const SizedBox(width: 24),

                  // 🔴 RIGHT: Recent Payslips
                  if (!isMobile)
                    Expanded(
                      flex: 1,
                      child: Container(
                        decoration: BoxDecoration(color: isDark ? const Color(0xFF1A1A1A) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: primaryGold.withAlpha(50))),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Text('Recent Payslips 💸', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                            ),
                            const Divider(height: 1),
                            Expanded(
                              child: StreamBuilder<QuerySnapshot>(
                                stream: FirebaseFirestore.instance.collection('payroll_records').orderBy('datePaid', descending: true).limit(10).snapshots(),
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
                                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No recent payrolls.', style: TextStyle(color: Colors.grey)));

                                  return ListView.separated(
                                    itemCount: snapshot.data!.docs.length,
                                    separatorBuilder: (c, i) => const Divider(),
                                    itemBuilder: (context, index) {
                                      final record = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                                      final double netPay = (record['netPay'] ?? 0.0).toDouble();

                                      String dateStr = 'Recently';
                                      if (record['datePaid'] != null) {
                                        dateStr = DateFormat('MMM dd, yyyy').format((record['datePaid'] as Timestamp).toDate());
                                      }

                                      return ListTile(
                                        title: Text(record['employeeName'] ?? 'Unknown', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                        subtitle: Text(dateStr, style: const TextStyle(fontSize: 12)),
                                        trailing: Text('Rs. ${netPay.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.w900, color: primaryGold, fontSize: 16)),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}