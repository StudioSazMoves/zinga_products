// lib/features/finance/presentation/widgets/income_summary_card.dart

import 'package:flutter/material.dart';

/// Reusable enterprise summary card displaying income and receivables metrics.
class IncomeSummaryCard extends StatelessWidget {
  final double todaysIncome;
  final double outstandingReceivables;
  final double monthlySummary;
  final double yearlySummary;

  const IncomeSummaryCard({
    super.key,
    required this.todaysIncome,
    required this.outstandingReceivables,
    required this.monthlySummary,
    required this.yearlySummary,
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
                  'Income & Receivables',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.arrow_downward_rounded, color: Colors.green, size: 20),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'LKR ${todaysIncome.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            const Text("Today's Income", style: TextStyle(fontSize: 11, color: Colors.grey)),
            const Divider(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Receivables:', style: TextStyle(fontSize: 12)),
                Text('LKR ${outstandingReceivables.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.orange)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Monthly Total:', style: TextStyle(fontSize: 12)),
                Text('LKR ${monthlySummary.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Yearly Total:', style: TextStyle(fontSize: 12)),
                Text('LKR ${yearlySummary.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}