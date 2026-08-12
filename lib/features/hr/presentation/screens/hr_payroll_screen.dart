// lib/features/hr/presentation/screens/hr_payroll_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HrPayrollScreen extends StatefulWidget {
  const HrPayrollScreen({super.key});

  @override
  State<HrPayrollScreen> createState() => _HrPayrollScreenState();
}

class _HrPayrollScreenState extends State<HrPayrollScreen> {

  void _showAddEmployeeDialog() {
    final nameController = TextEditingController();
    final roleController = TextEditingController();
    final rateController = TextEditingController();
    String wageType = 'Daily';
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final Color primaryGold = const Color(0xFFD4AF37);

            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
              title: Text('Add New Staff 👨‍💼', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
              content: SizedBox(
                width: 400,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildTextField(nameController, 'Employee Name', Icons.person, isDark, primaryGold),
                      const SizedBox(height: 16),
                      _buildTextField(roleController, 'Role (e.g. Packer, Driver)', Icons.work_outline, isDark, primaryGold),
                      const SizedBox(height: 16),

                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(border: Border.all(color: isDark ? Colors.white24 : Colors.black12), borderRadius: BorderRadius.circular(4)),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: wageType,
                            isExpanded: true,
                            dropdownColor: isDark ? Colors.grey.shade900 : Colors.white,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                            items: ['Daily', 'Monthly'].map((c) => DropdownMenuItem(value: c, child: Text('$c Wage'))).toList(),
                            onChanged: (val) => setDialogState(() => wageType = val!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(rateController, wageType == 'Daily' ? 'Daily Rate (Rs.)' : 'Monthly Salary (Rs.)', Icons.monetization_on, isDark, primaryGold, isNumber: true),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87),
                  onPressed: isLoading ? null : () async {
                    if (nameController.text.isEmpty || rateController.text.isEmpty) return;
                    setDialogState(() => isLoading = true);

                    await FirebaseFirestore.instance.collection('employees').add({
                      'name': nameController.text.trim(),
                      'role': roleController.text.trim(),
                      'wageType': wageType,
                      'baseWage': double.tryParse(rateController.text.trim()) ?? 0.0,
                      'daysWorked': 0,
                      'advancesTaken': 0.0,
                      'otAllowance': 0.0, // 🔴 අලුත් OT ෆීල්ඩ් එක
                      'joinedAt': FieldValue.serverTimestamp(),
                    });

                    if (context.mounted) Navigator.pop(context);
                  },
                  child: isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Save Employee', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
      ),
    );
  }

  void _showAdvanceDialog(String docId, String name, double currentAdvance) {
    final advanceController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final Color primaryGold = const Color(0xFFD4AF37);

            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
              title: Text('Give Advance to $name 💵', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
              content: _buildTextField(advanceController, 'Advance Amount (Rs.)', Icons.money, isDark, primaryGold, isNumber: true),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryGold, foregroundColor: Colors.black87),
                  onPressed: isLoading ? null : () async {
                    if (advanceController.text.isEmpty) return;
                    setDialogState(() => isLoading = true);

                    double newAdvance = double.tryParse(advanceController.text.trim()) ?? 0.0;

                    await FirebaseFirestore.instance.collection('employees').doc(docId).update({
                      'advancesTaken': currentAdvance + newAdvance,
                    });

                    if (context.mounted) Navigator.pop(context);
                  },
                  child: isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Update Advance', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
      ),
    );
  }

  // 🔴 අලුත් OT / Bonus එකතු කිරීමේ Dialog එක
  void _showOTDialog(String docId, String name, double currentOT) {
    final otController = TextEditingController();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final Color primaryGold = const Color(0xFFD4AF37);

            return AlertDialog(
              backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
              title: Text('Add OT / Bonus for $name ⏳', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
              content: _buildTextField(otController, 'OT Amount (Rs.)', Icons.more_time_rounded, isDark, primaryGold, isNumber: true),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
                  onPressed: isLoading ? null : () async {
                    if (otController.text.isEmpty) return;
                    setDialogState(() => isLoading = true);

                    double newOT = double.tryParse(otController.text.trim()) ?? 0.0;

                    await FirebaseFirestore.instance.collection('employees').doc(docId).update({
                      'otAllowance': currentOT + newOT,
                    });

                    if (context.mounted) Navigator.pop(context);
                  },
                  child: isLoading ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Add OT', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            );
          }
      ),
    );
  }

  void _showSettlePayDialog(String docId, Map<String, dynamic> emp) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bool isDaily = emp['wageType'] == 'Daily';
    final double baseWage = (emp['baseWage'] ?? 0.0).toDouble();
    final int daysWorked = emp['daysWorked'] ?? 0;
    final double advances = (emp['advancesTaken'] ?? 0.0).toDouble();
    final double otAmount = (emp['otAllowance'] ?? 0.0).toDouble(); // 🔴 OT ගාණ ලබාගැනීම

    // 🔴 පඩි හැදෙන අලුත් සූත්‍රය (OT එකතු වෙනවා)
    final double baseGross = isDaily ? (baseWage * daysWorked) : baseWage;
    final double grossPay = baseGross + otAmount;
    final double netPay = grossPay - advances;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF141414) : Colors.white,
        title: Text('Settle Pay for ${emp['name']} 💰', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Wage Type: ${emp['wageType']}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
            if (isDaily) Text('Worked: $daysWorked Days x Rs. $baseWage'),
            if (!isDaily) Text('Monthly Salary: Rs. $baseWage'),
            const SizedBox(height: 8),
            Text('Base Pay: Rs. $baseGross', style: const TextStyle(fontWeight: FontWeight.bold)),
            Text('+ OT / Bonus: Rs. $otAmount', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
            Text('- Advances: Rs. $advances', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
            const Divider(),
            Text('Net Payable: Rs. $netPay', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
            onPressed: () async {
              // 🔴 පඩි ගෙව්වාට පස්සේ දවස්, ඇඩ්වාන්ස් සහ OT බිංදුව කරනවා
              await FirebaseFirestore.instance.collection('employees').doc(docId).update({
                'daysWorked': 0,
                'advancesTaken': 0.0,
                'otAllowance': 0.0,
              });
              if (context.mounted) Navigator.pop(context);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment Settled Successfully!'), backgroundColor: Colors.green));
              }
            },
            child: const Text('Confirm Payment', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, bool isDark, Color gold, {bool isNumber = false}) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: isDark ? Colors.white38 : Colors.black38),
        enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: isDark ? Colors.white24 : Colors.black12)),
        focusedBorder: OutlineInputBorder(borderSide: BorderSide(color: gold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddEmployeeDialog,
        backgroundColor: primaryGold,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add Staff', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('HR & Payroll Management 💼', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
            Text('Manage staff, attendance, overtime (OT) and payments.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
            const SizedBox(height: 24),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('employees').orderBy('joinedAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) return Center(child: CircularProgressIndicator(color: primaryGold));
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Center(child: Text('No staff found. Add your team members!', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)));
                  }

                  final employees = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: employees.length,
                    itemBuilder: (context, index) {
                      final doc = employees[index];
                      final emp = doc.data() as Map<String, dynamic>;

                      final bool isDaily = emp['wageType'] == 'Daily';
                      final int daysWorked = emp['daysWorked'] ?? 0;
                      final double advances = (emp['advancesTaken'] ?? 0.0).toDouble();
                      final double otAmount = (emp['otAllowance'] ?? 0.0).toDouble(); // 🔴 OT

                      return Card(
                        color: isDark ? const Color(0xFF141414) : Colors.white,
                        margin: const EdgeInsets.only(bottom: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: isDark ? Colors.white10 : Colors.black12)),
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(emp['name'] ?? 'Unknown', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
                                      const SizedBox(height: 4),
                                      Text(emp['role'] ?? 'Staff', style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                                    ],
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(color: isDaily ? Colors.blue.withAlpha(30) : Colors.purple.withAlpha(30), borderRadius: BorderRadius.circular(6), border: Border.all(color: isDaily ? Colors.blue : Colors.purple)),
                                    child: Text(isDaily ? 'Daily Wage' : 'Monthly Wage', style: TextStyle(color: isDaily ? Colors.blue : Colors.purple, fontSize: 12, fontWeight: FontWeight.bold)),
                                  ),
                                ],
                              ),
                              const Divider(height: 24),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Rate: Rs. ${emp['baseWage']}', style: TextStyle(color: primaryGold, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Text('Adv: Rs. $advances', style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 12)),
                                          const SizedBox(width: 12),
                                          Text('OT: Rs. $otAmount', style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold, fontSize: 12)), // 🔴 පෙන්වන OT ගාණ
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (isDaily)
                                    Row(
                                      children: [
                                        const Text('Worked: ', style: TextStyle(color: Colors.grey)),
                                        Text('$daysWorked Days', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  if (isDaily)
                                    ElevatedButton.icon(
                                      onPressed: () async {
                                        await FirebaseFirestore.instance.collection('employees').doc(doc.id).update({'daysWorked': daysWorked + 1});
                                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('+1 Day Added for ${emp['name']}'), backgroundColor: Colors.blue, duration: const Duration(seconds: 1)));
                                      },
                                      icon: const Icon(Icons.co_present_rounded, size: 16),
                                      label: const Text('Add 1 Day'),
                                      style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent.withAlpha(40), foregroundColor: Colors.blueAccent, elevation: 0),
                                    ),

                                  // 🔴 අලුත් Add OT බොත්තම
                                  ElevatedButton.icon(
                                    onPressed: () => _showOTDialog(doc.id, emp['name'], otAmount),
                                    icon: const Icon(Icons.more_time_rounded, size: 16),
                                    label: const Text('Add OT'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue.withAlpha(40), foregroundColor: Colors.blue, elevation: 0),
                                  ),

                                  ElevatedButton.icon(
                                    onPressed: () => _showAdvanceDialog(doc.id, emp['name'], advances),
                                    icon: const Icon(Icons.money_off_rounded, size: 16),
                                    label: const Text('Give Advance'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange.withAlpha(40), foregroundColor: Colors.orange, elevation: 0),
                                  ),
                                  ElevatedButton.icon(
                                    onPressed: () => _showSettlePayDialog(doc.id, emp),
                                    icon: const Icon(Icons.payments_rounded, size: 16),
                                    label: const Text('Settle Pay'),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white, elevation: 1),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                                    onPressed: () async {
                                      await FirebaseFirestore.instance.collection('employees').doc(doc.id).delete();
                                    },
                                  )
                                ],
                              )
                            ],
                          ),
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
    );
  }
}