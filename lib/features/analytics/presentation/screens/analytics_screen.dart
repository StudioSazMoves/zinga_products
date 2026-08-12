// lib/features/analytics/presentation/screens/analytics_screen.dart

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();
  String _selectedCategory = 'Utility Bills';
  bool _isSaving = false;

  final List<String> _categories = [
    'Utility Bills',
    'Rent',
    'Marketing & Ads',
    'Transport & Fuel',
    'Maintenance',
    'Other Expenses'
  ];

  void _showExpenseDialog(bool isDark, Color primaryGold) {
    _titleController.clear();
    _amountController.clear();
    _notesController.clear();
    _selectedCategory = 'Utility Bills';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        backgroundColor: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.redAccent.withAlpha(30), shape: BoxShape.circle),
              child: const Icon(Icons.money_off_rounded, color: Colors.redAccent),
            ),
            const SizedBox(width: 12),
            Text('Log New Expense', style: TextStyle(color: isDark ? Colors.white : Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: SizedBox(
          width: 400,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 8),
                  _buildDialogTextField(_titleController, 'Expense Title (e.g. Electricity Bill)', Icons.edit_note_rounded, isDark),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    value: _selectedCategory,
                    dropdownColor: isDark ? const Color(0xFF2A2A2A) : Colors.white,
                    style: TextStyle(color: isDark ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      labelText: 'Category',
                      prefixIcon: const Icon(Icons.category_rounded, color: Colors.grey),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
                    ),
                    items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                    onChanged: (val) => setState(() => _selectedCategory = val!),
                  ),
                  const SizedBox(height: 16),

                  _buildDialogTextField(_amountController, 'Amount (Rs.)', Icons.attach_money_rounded, isDark, isNumber: true),
                  const SizedBox(height: 16),

                  _buildDialogTextField(_notesController, 'Notes (Optional)', Icons.sticky_note_2_rounded, isDark, maxLines: 2),
                ],
              ),
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: primaryGold,
                foregroundColor: Colors.black87,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)
            ),
            onPressed: _isSaving ? null : _saveExpense,
            child: _isSaving
                ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.black87, strokeWidth: 2))
                : const Text('Save Expense', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogTextField(TextEditingController controller, String label, IconData icon, bool isDark, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      style: TextStyle(color: isDark ? Colors.white : Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        labelStyle: TextStyle(color: isDark ? Colors.white54 : Colors.black54),
      ),
      validator: (value) => value!.isEmpty && !label.contains('Optional') ? 'Required field' : null,
    );
  }

  Future<void> _saveExpense() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      await FirebaseFirestore.instance.collection('expenses').add({
        'title': _titleController.text.trim(),
        'category': _selectedCategory,
        'amount': double.tryParse(_amountController.text.trim()) ?? 0.0,
        'notes': _notesController.text.trim(),
        'date': FieldValue.serverTimestamp(),
      });

      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Expense Logged Successfully! ✅'), backgroundColor: Colors.green));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteExpense(String docId) async {
    bool confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Expense? ⚠️'),
        content: const Text('Are you sure you want to delete this record?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white), onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
        ],
      ),
    ) ?? false;

    if (confirm) {
      await FirebaseFirestore.instance.collection('expenses').doc(docId).delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color primaryGold = const Color(0xFFD4AF37);
    final Color darkGreen = const Color(0xFF0F3E21);
    final isMobile = MediaQuery.of(context).size.width < 900;
    final currencyFormat = NumberFormat.currency(symbol: 'LKR ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Padding(
        padding: EdgeInsets.all(isMobile ? 16.0 : 32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🔴 Header Area
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Profit & Expense Analytics 📊', style: TextStyle(fontSize: isMobile ? 24 : 28, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                    const SizedBox(height: 4),
                    Text('Track your real net profit and business expenses.', style: TextStyle(color: isDark ? Colors.white54 : Colors.black54)),
                  ],
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent.withAlpha(20), foregroundColor: Colors.redAccent, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16), elevation: 0, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30))),
                  onPressed: () => _showExpenseDialog(isDark, primaryGold),
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  label: const Text('Log Manual Expense', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // 🔴 Real-time Calculation Streams
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance.collection('orders').snapshots(),
                builder: (context, ordersSnapshot) {
                  return StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance.collection('procurements').snapshots(),
                      builder: (context, procSnapshot) {
                        return StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance.collection('payroll_records').snapshots(),
                            builder: (context, paySnapshot) {
                              return StreamBuilder<QuerySnapshot>(
                                  stream: FirebaseFirestore.instance.collection('expenses').orderBy('date', descending: true).snapshots(),
                                  builder: (context, expSnapshot) {

                                    if (!ordersSnapshot.hasData || !procSnapshot.hasData || !paySnapshot.hasData || !expSnapshot.hasData) {
                                      return Center(child: CircularProgressIndicator(color: primaryGold));
                                    }

                                    // 1. Calculate Total Income (Only Delivered / Completed Orders)
                                    double totalRevenue = 0;
                                    for (var doc in ordersSnapshot.data!.docs) {
                                      final data = doc.data() as Map<String, dynamic>;
                                      if (data['status'] == 'Delivered' || data['status'] == 'Completed') {
                                        totalRevenue += (data['totalAmount'] ?? 0).toDouble();
                                      }
                                    }

                                    // 2. Calculate Procurements Cost (Only 'Received' Procurements with grandTotal) 🔴 Fixed!
                                    double totalProcurement = 0;
                                    for (var doc in procSnapshot.data!.docs) {
                                      final data = doc.data() as Map<String, dynamic>;
                                      if (data['status'] == 'Received') {
                                        totalProcurement += (data['grandTotal'] ?? 0).toDouble();
                                      }
                                    }

                                    // 3. Calculate Payroll Cost 🔴 Fixed!
                                    double totalPayroll = 0;
                                    for (var doc in paySnapshot.data!.docs) {
                                      final data = doc.data() as Map<String, dynamic>;
                                      totalPayroll += (data['netPay'] ?? 0).toDouble();
                                    }

                                    // 4. Calculate Custom Expenses
                                    double totalOtherExp = 0;
                                    final otherExpensesDocs = expSnapshot.data!.docs;
                                    for (var doc in otherExpensesDocs) {
                                      totalOtherExp += ((doc.data() as Map<String, dynamic>)['amount'] ?? 0).toDouble();
                                    }

                                    // 5. Final Calculations
                                    double totalExpenses = totalProcurement + totalPayroll + totalOtherExp;
                                    double netProfit = totalRevenue - totalExpenses;
                                    bool isProfit = netProfit >= 0;
                                    double margin = totalRevenue > 0 ? (netProfit / totalRevenue) * 100 : 0.0;

                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // 🔴 Top Summary Cards
                                        GridView.count(
                                          crossAxisCount: isMobile ? 1 : 3,
                                          crossAxisSpacing: 24,
                                          mainAxisSpacing: 16,
                                          shrinkWrap: true,
                                          physics: const NeverScrollableScrollPhysics(),
                                          childAspectRatio: isMobile ? 2.5 : 2.0,
                                          children: [
                                            _buildAnalyticsCard('Total Revenue 📈', currencyFormat.format(totalRevenue), Colors.green, isDark),
                                            _buildAnalyticsCard('Total Expenses 📉', currencyFormat.format(totalExpenses), Colors.redAccent, isDark),

                                            // Net Profit Super Card
                                            Container(
                                              padding: const EdgeInsets.all(24),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: isProfit ? [darkGreen, const Color(0xFF1E5C3A)] : [Colors.red.shade900, Colors.red.shade700],
                                                  begin: Alignment.topLeft, end: Alignment.bottomRight,
                                                ),
                                                borderRadius: BorderRadius.circular(16),
                                                boxShadow: [BoxShadow(color: (isProfit ? darkGreen : Colors.redAccent).withAlpha(100), blurRadius: 20, offset: const Offset(0, 8))],
                                              ),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(isProfit ? 'NET PROFIT 💰' : 'NET LOSS ⚠️', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, fontSize: 14)),
                                                      Container(
                                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                        decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20)),
                                                        child: Text('Margin: ${margin.toStringAsFixed(1)}%', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                                                      )
                                                    ],
                                                  ),
                                                  const Spacer(),
                                                  Text(currencyFormat.format(netProfit.abs()), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Colors.white)),
                                                ],
                                              ),
                                            )
                                          ],
                                        ),
                                        const SizedBox(height: 32),

                                        // 🔴 Expenses Breakdown & List
                                        Expanded(
                                          child: Row(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              // Left: Expense Breakdown
                                              if (!isMobile)
                                                Expanded(
                                                  flex: 1,
                                                  child: Container(
                                                    padding: const EdgeInsets.all(24),
                                                    decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text('Expense Breakdown', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                                                        const Divider(height: 32),
                                                        _buildExpenseRow('Raw Materials & Sourcing', totalProcurement, Colors.orangeAccent),
                                                        const SizedBox(height: 20),
                                                        _buildExpenseRow('Employee Payroll', totalPayroll, Colors.blueAccent),
                                                        const SizedBox(height: 20),
                                                        _buildExpenseRow('Manual / Other Expenses', totalOtherExp, Colors.purpleAccent),
                                                        const Spacer(),

                                                        // Visual Progress Bar for expenses
                                                        if (totalRevenue > 0) ...[
                                                          const Text('Expense to Revenue Ratio', style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                                                          const SizedBox(height: 8),
                                                          ClipRRect(
                                                            borderRadius: BorderRadius.circular(10),
                                                            child: LinearProgressIndicator(
                                                              value: (totalExpenses / totalRevenue).clamp(0.0, 1.0),
                                                              minHeight: 10,
                                                              backgroundColor: Colors.grey.shade300,
                                                              valueColor: AlwaysStoppedAnimation<Color>(totalExpenses > totalRevenue ? Colors.redAccent : primaryGold),
                                                            ),
                                                          )
                                                        ]
                                                      ],
                                                    ),
                                                  ),
                                                ),

                                              if (!isMobile) const SizedBox(width: 24),

                                              // Right: Other Expenses Log
                                              Expanded(
                                                flex: 2,
                                                child: Container(
                                                  decoration: BoxDecoration(color: isDark ? const Color(0xFF141414) : Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: isDark ? Colors.white10 : Colors.black12)),
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Padding(
                                                        padding: const EdgeInsets.all(24.0),
                                                        child: Text('Manual Expenses Log 📉', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87)),
                                                      ),
                                                      const Divider(height: 1),
                                                      Expanded(
                                                        child: otherExpensesDocs.isEmpty
                                                            ? Center(child: Text('No custom expenses logged yet.', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey)))
                                                            : ListView.separated(
                                                          padding: const EdgeInsets.all(16),
                                                          itemCount: otherExpensesDocs.length,
                                                          separatorBuilder: (c, i) => Divider(color: isDark ? Colors.white10 : Colors.black12),
                                                          itemBuilder: (context, index) {
                                                            final doc = otherExpensesDocs[index];
                                                            final data = doc.data() as Map<String, dynamic>;

                                                            String dateStr = 'Recently';
                                                            if (data['date'] != null) {
                                                              dateStr = DateFormat('MMM dd, yyyy - hh:mm a').format((data['date'] as Timestamp).toDate());
                                                            }

                                                            return ListTile(
                                                              leading: Container(
                                                                padding: const EdgeInsets.all(12),
                                                                decoration: BoxDecoration(color: Colors.redAccent.withAlpha(20), borderRadius: BorderRadius.circular(12)),
                                                                child: const Icon(Icons.receipt_long_rounded, color: Colors.redAccent),
                                                              ),
                                                              title: Text(data['title'] ?? 'Unknown', style: TextStyle(fontWeight: FontWeight.bold, color: isDark ? Colors.white : Colors.black87, fontSize: 16)),
                                                              subtitle: Padding(
                                                                padding: const EdgeInsets.only(top: 4.0),
                                                                child: Text('${data['category']}  |  $dateStr\n${data['notes'] ?? ''}', style: TextStyle(color: isDark ? Colors.white54 : Colors.grey, fontSize: 12)),
                                                              ),
                                                              trailing: Row(
                                                                mainAxisSize: MainAxisSize.min,
                                                                children: [
                                                                  Text('- ${currencyFormat.format(data['amount'])}', style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.redAccent, fontSize: 16)),
                                                                  const SizedBox(width: 16),
                                                                  IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.grey, size: 20), onPressed: () => _deleteExpense(doc.id)),
                                                                ],
                                                              ),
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
                                    );
                                  }
                              );
                            }
                        );
                      }
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnalyticsCard(String title, String value, Color color, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1A1A1A) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isDark ? Colors.white10 : Colors.black12),
        boxShadow: [BoxShadow(color: color.withAlpha(10), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: TextStyle(color: isDark ? Colors.white70 : Colors.black54, fontWeight: FontWeight.bold, fontSize: 14)),
              Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: color.withAlpha(20), shape: BoxShape.circle), child: Icon(Icons.analytics_rounded, color: color, size: 18)),
            ],
          ),
          const Spacer(),
          Text(value, style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: isDark ? Colors.white : Colors.black87)),
        ],
      ),
    );
  }

  Widget _buildExpenseRow(String label, double amount, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
        Text('Rs. ${amount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}