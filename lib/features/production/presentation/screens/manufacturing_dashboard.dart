// lib/features/production/presentation/screens/manufacturing_dashboard.dart

import 'package:flutter/material.dart';
import '../widgets/production_summary_widget.dart';
import '../widgets/machine_status_widget.dart';
import '../widgets/production_chart_widget.dart';

/// Master Manufacturing ERP Dashboard for ZINGA PRODUCTS Herbal Manufacturing.
class ManufacturingDashboard extends StatelessWidget {
  const ManufacturingDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZINGA PRODUCTS - Manufacturing Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Production Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const ProductionSummaryWidget(
              todaysProduction: 1250.5,
              runningOrders: 4,
              pendingOrders: 7,
              completedOrders: 18,
              rejectedQuantity: 12.0,
            ),
            const SizedBox(height: 20),
            const ProductionChartWidget(
              yieldPercentage: 96.5,
              productionEfficiency: 91.2,
            ),
            const SizedBox(height: 20),
            const Text(
              'Floor Machinery Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ListView(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: const [
                MachineStatusWidget(
                  machineName: 'Industrial Mixer Alpha',
                  status: 'Running',
                  currentBatch: 'BATCH-2026-0801',
                ),
                MachineStatusWidget(
                  machineName: 'Herbal Grinding Mill Beta',
                  status: 'Running',
                  currentBatch: 'BATCH-2026-0802',
                ),
                MachineStatusWidget(
                  machineName: 'Thermal Dryer Unit 01',
                  status: 'Idle',
                  currentBatch: '',
                ),
                MachineStatusWidget(
                  machineName: 'Automated Packaging Line',
                  status: 'Maintenance',
                  currentBatch: '',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}