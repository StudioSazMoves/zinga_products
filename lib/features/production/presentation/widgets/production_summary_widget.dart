// lib/features/production/presentation/widgets/production_summary_widget.dart

import 'package:flutter/material.dart';
import 'production_statistics_card.dart';

/// Encapsulates the summary grid showing production orders and quantity metrics.
class ProductionSummaryWidget extends StatelessWidget {
  final double todaysProduction;
  final int runningOrders;
  final int pendingOrders;
  final int completedOrders;
  final double rejectedQuantity;

  const ProductionSummaryWidget({
    super.key,
    required this.todaysProduction,
    required this.runningOrders,
    required this.pendingOrders,
    required this.completedOrders,
    required this.rejectedQuantity,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        ProductionStatisticsCard(
          title: "Today's Production",
          value: "${todaysProduction.toStringAsFixed(1)} kg",
          icon: Icons.precision_manufacturing,
          iconColor: Colors.green,
          subtitle: "Output recorded today",
        ),
        ProductionStatisticsCard(
          title: "Running Orders",
          value: "$runningOrders",
          icon: Icons.play_arrow_rounded,
          iconColor: Colors.blue,
          subtitle: "Active on floor",
        ),
        ProductionStatisticsCard(
          title: "Pending Orders",
          value: "$pendingOrders",
          icon: Icons.hourglass_empty_rounded,
          iconColor: Colors.orange,
          subtitle: "Scheduled/Planned",
        ),
        ProductionStatisticsCard(
          title: "Completed Orders",
          value: "$completedOrders",
          icon: Icons.done_all_rounded,
          iconColor: Colors.teal,
          subtitle: "Successfully closed",
        ),
        ProductionStatisticsCard(
          title: "Rejected Quantity",
          value: "${rejectedQuantity.toStringAsFixed(1)} kg",
          icon: Icons.warning_amber_rounded,
          iconColor: Colors.red,
          subtitle: "Failed QC inspection",
        ),
        ProductionStatisticsCard(
          title: "Material Consumption",
          value: "Active",
          icon: Icons.inventory_2_outlined,
          iconColor: Colors.purple,
          subtitle: "Auto deducted",
        ),
      ],
    );
  }
}