// lib/features/finance/presentation/widgets/expense_summary_card.dart

import 'package:flutter/material.dart';

/// Reusable enterprise summary card displaying expense and payables metrics.
class ExpenseSummaryCard extends StatelessWidget {
  final double todaysExpenses;
  final double outstandingPayables;
  final double profit;
  final double loss;

  const ExpenseSummaryCard({
    super.key,
    required this.todaysExpenses,
    required this.outstandingPayables,
    required this.profit,
    required this.loss,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Expenses & Net Position',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_upward_rounded, color: Colors.red, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'LKR ${todaysExpenses.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const Text("Today's Expenses", style: TextStyle(fontSize: 11, color: Colors.grey)),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Payables:', style: TextStyle(fontSize: 12)),
                Text('LKR ${outstandingPayables.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.purple)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Net Profit:', style: TextStyle(fontSize: 12)),
                Text('LKR ${profit.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.teal)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Net Loss:', style: TextStyle(fontSize: 12)),
                Text('LKR ${loss.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.deepOrange)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}