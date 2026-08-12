// lib/features/finance/presentation/screens/finance_dashboard.dart

import 'package:flutter/material.dart';
import '../widgets/income_summary_card.dart';
import '../widgets/expense_summary_card.dart';
import '../widgets/cash_flow_widget.dart';
import '../widgets/financial_chart_widget.dart';

/// Master Finance ERP Dashboard for ZINGA PRODUCTS Herbal Manufacturing.
class FinanceDashboard extends StatelessWidget {
  const FinanceDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ZINGA PRODUCTS - Finance & Accounting Dashboard'),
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
              'Liquidity & Cash Position',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const CashFlowWidget(
              cashBalance: 450250.0,
              bankBalance: 12850400.0,
            ),
            const SizedBox(height: 20),
            const Text(
              'Income & Expense Overview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: const [
                Expanded(
                  child: IncomeSummaryCard(
                    todaysIncome: 345000.0,
                    outstandingReceivables: 1250000.0,
                    monthlySummary: 9850000.0,
                    yearlySummary: 112500000.0,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: ExpenseSummaryCard(
                    todaysExpenses: 120000.0,
                    outstandingPayables: 850000.0,
                    profit: 225000.0,
                    loss: 0.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const FinancialChartWidget(
              monthlySummary: 9850000.0,
              yearlySummary: 112500000.0,
            ),
          ],
        ),
      ),
    );
  }
}