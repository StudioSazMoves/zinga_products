// lib/features/finance/presentation/widgets/financial_chart_widget.dart

import 'package:flutter/material.dart';

/// Visualizes financial performance ratios and analytics.
class FinancialChartWidget extends StatelessWidget {
  final double monthlySummary;
  final double yearlySummary;

  const FinancialChartWidget({
    super.key,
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
          children: [
            const Text(
              'Financial Performance Analytics',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: 0.78,
              backgroundColor: Colors.grey.shade200,
              color: Colors.teal,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Monthly Revenue Target Achievement', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const Text('78.0%', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: 0.85,
              backgroundColor: Colors.grey.shade200,
              color: Colors.blue,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Yearly Budget Execution Ratio', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const Text('85.0%', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}