// lib/features/sales/presentation/widgets/receipt_preview.dart

import 'package:flutter/material.dart';

/// POS Thermal Receipt Preview widget formatted for ZINGA PRODUCTS.
class ReceiptPreviewWidget extends StatelessWidget {
  final String invoiceNumber;
  final String customerName;
  final List<Map<String, dynamic>> items;
  final double subTotal;
  final double discount;
  final double tax;
  final double grandTotal;
  final double paidAmount;
  final double balance;
  final String paymentMethod;
  final VoidCallback onPrint;

  const ReceiptPreviewWidget({
    super.key,
    required this.invoiceNumber,
    required this.customerName,
    required this.items,
    required this.subTotal,
    required this.discount,
    required this.tax,
    required this.grandTotal,
    required this.paidAmount,
    required this.balance,
    required this.paymentMethod,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Receipt Preview'),
          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
        ],
      ),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(12),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Text('ZINGA PRODUCTS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const Text('CNS Healthy Expert (Pvt) Ltd', style: TextStyle(fontSize: 11, color: Colors.grey)),
                const Text('Herbal Manufacturing & POS', style: TextStyle(fontSize: 10, color: Colors.grey)),
                const Divider(height: 16),
                Align(alignment: Alignment.centerLeft, child: Text('Invoice: $invoiceNumber', style: const TextStyle(fontSize: 12))),
                Align(alignment: Alignment.centerLeft, child: Text('Customer: $customerName', style: const TextStyle(fontSize: 12))),
                Align(alignment: Alignment.centerLeft, child: Text('Date: ${DateTime.now().toLocal().toString().split('.').first}', style: const TextStyle(fontSize: 12))),
                const Divider(height: 16),
                ...items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(child: Text('${item['name']} x${item['quantity']}', style: const TextStyle(fontSize: 12))),
                      Text('LKR ${((item['price'] as num) * (item['quantity'] as num)).toStringAsFixed(2)}', style: const TextStyle(fontSize: 12)),
                    ],
                  ),
                )),
                const Divider(height: 16),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Subtotal:', style: TextStyle(fontSize: 12)), Text('LKR ${subTotal.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12))]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Discount:', style: TextStyle(fontSize: 12)), Text('LKR ${discount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12))]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Tax (VAT):', style: TextStyle(fontSize: 12)), Text('LKR ${tax.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12))]),
                const Divider(height: 8),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Grand Total:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)), Text('LKR ${grandTotal.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13))]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Paid ($paymentMethod):', style: const TextStyle(fontSize: 12)), Text('LKR ${paidAmount.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12))]),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Change:', style: TextStyle(fontSize: 12)), Text('LKR ${balance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12))]),
                const Divider(height: 16),
                const Text('Thank you for shopping with us!', style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic)),
              ],
            ),
          ),
        ),
      ),
      actions: [
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white),
          onPressed: () {
            onPrint();
            Navigator.pop(context);
          },
          icon: const Icon(Icons.print_rounded),
          label: const Text('Print Receipt'),
        ),
      ],
    );
  }
}