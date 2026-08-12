// lib/features/sales/presentation/widgets/checkout_dialog.dart

import 'package:flutter/material.dart';

/// Enterprise Checkout & Payment Dialog supporting Cash, Credit Cards, and Balance calculation.
class CheckoutDialog extends StatefulWidget {
  final double grandTotal;
  final Function(String paymentMethod, double paidAmount) onCompletePayment;

  const CheckoutDialog({
    super.key,
    required this.grandTotal,
    required this.onCompletePayment,
  });

  @override
  State<CheckoutDialog> createState() => _CheckoutDialogState();
}

class _CheckoutDialogState extends State<CheckoutDialog> {
  String _selectedMethod = 'Cash';
  final TextEditingController _paidController = TextEditingController();
  double _balance = 0.0;

  @override
  void initState() {
    super.initState();
    _paidController.text = widget.grandTotal.toStringAsFixed(2);
    _paidController.addListener(_calculateBalance);
  }

  void _calculateBalance() {
    final paid = double.tryParse(_paidController.text) ?? 0.0;
    setState(() {
      _balance = paid - widget.grandTotal;
    });
  }

  @override
  void dispose() {
    _paidController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('POS Checkout & Payment'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Grand Total: LKR ${widget.grandTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.teal)),
            const SizedBox(height: 16),
            const Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _selectedMethod,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: ['Cash', 'Credit Card', 'Bank Transfer', 'Mobile Wallet']
                  .map((method) => DropdownMenuItem(value: method, child: Text(method)))
                  .toList(),
              onChanged: (val) => setState(() => _selectedMethod = val ?? 'Cash'),
            ),
            const SizedBox(height: 16),
            const Text('Amount Paid', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _paidController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(border: OutlineInputBorder(), prefixText: 'LKR '),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Change / Balance:', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('LKR ${_balance >= 0 ? _balance.toStringAsFixed(2) : '0.00'}', style: TextStyle(fontWeight: FontWeight.bold, color: _balance >= 0 ? Colors.green : Colors.red)),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
          onPressed: () {
            final paid = double.tryParse(_paidController.text) ?? 0.0;
            if (paid < widget.grandTotal) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Paid amount is less than grand total!')),
              );
              return;
            }
            widget.onCompletePayment(_selectedMethod, paid);
            Navigator.pop(context);
          },
          child: const Text('Complete Payment'),
        ),
      ],
    );
  }
}