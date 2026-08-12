// lib/features/finance/presentation/widgets/cash_flow_widget.dart

import 'package:flutter/material.dart';

/// Enterprise Cash Flow widget displaying liquidity across Cash Balances and Bank Balances.
class CashFlowWidget extends StatelessWidget {
  final double cashBalance;
  final double bankBalance;

  const CashFlowWidget({
    super.key,
    required this.cashBalance,
    required this.bankBalance,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.wallet, color: Colors.teal, size: 20),
                      SizedBox(width: 8),
                      Text('Cash Drawer Balance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('LKR ${cashBalance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Card(
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Icon(Icons.account_balance, color: Colors.blue, size: 20),
                      SizedBox(width: 8),
                      Text('Corporate Bank Balance', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('LKR ${bankBalance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}