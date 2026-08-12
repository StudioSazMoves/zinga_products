// lib/features/production/presentation/widgets/production_chart_widget.dart

import 'package:flutter/material.dart';

/// Visualizes Yield Percentage and Production Efficiency analytics.
class ProductionChartWidget extends StatelessWidget {
  final double yieldPercentage;
  final double productionEfficiency;

  const ProductionChartWidget({
    super.key,
    required this.yieldPercentage,
    required this.productionEfficiency,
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
              'Performance & Yield Analytics',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: yieldPercentage / 100,
              backgroundColor: Colors.grey.shade200,
              color: Colors.green,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Yield Percentage', style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text('${yieldPercentage.toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: productionEfficiency / 100,
              backgroundColor: Colors.grey.shade200,
              color: Colors.blue,
              minHeight: 12,
              borderRadius: BorderRadius.circular(6),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Production Efficiency', style: TextStyle(color: Colors.grey, fontSize: 13)),
                Text('${productionEfficiency.toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}