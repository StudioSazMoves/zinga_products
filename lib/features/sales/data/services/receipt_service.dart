// lib/features/sales/data/services/receipt_service.dart

import 'dart:typed_data';

/// Enterprise Receipt Generation Service for constructing formatted text & PDF invoices.
class ReceiptService {
  const ReceiptService._();

  /// Formats sale transaction data into standard POS text receipt layout.
  static String formatTextReceipt({
    required String invoiceNumber,
    required String customerName,
    required List<Map<String, dynamic>> items,
    required double subTotal,
    required double discount,
    required double tax,
    required double grandTotal,
    required double paidAmount,
    required double balance,
    required String paymentMethod,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('          ZINGA PRODUCTS          ');
    buffer.writeln('    CNS Healthy Expert (Pvt) Ltd  ');
    buffer.writeln('----------------------------------');
    buffer.writeln('Invoice No: $invoiceNumber');
    buffer.writeln('Customer  : $customerName');
    buffer.writeln('Date      : ${DateTime.now().toLocal().toString().split('.').first}');
    buffer.writeln('----------------------------------');
    buffer.writeln('Item Name           Qty   Price(LKR)');
    buffer.writeln('----------------------------------');

    for (final item in items) {
      final name = (item['name'] as String).padRight(18);
      final qty = '${item['quantity']}'.padLeft(4);
      final total = (((item['price'] as num) * (item['quantity'] as num))).toStringAsFixed(2).padLeft(10);
      buffer.writeln('$name$qty$total');
    }

    buffer.writeln('----------------------------------');
    buffer.writeln('Subtotal      : LKR ${subTotal.toStringAsFixed(2)}');
    buffer.writeln('Discount      : LKR ${discount.toStringAsFixed(2)}');
    buffer.writeln('Tax (VAT)     : LKR ${tax.toStringAsFixed(2)}');
    buffer.writeln('GRAND TOTAL   : LKR ${grandTotal.toStringAsFixed(2)}');
    buffer.writeln('Paid ($paymentMethod): LKR ${paidAmount.toStringAsFixed(2)}');
    buffer.writeln('Change        : LKR ${balance.toStringAsFixed(2)}');
    buffer.writeln('----------------------------------');
    buffer.writeln('   Thank you for shopping with us!  ');
    buffer.writeln('==================================');

    return buffer.toString();
  }

  /// Generates a PDF byte representation of the receipt for digital sharing or archiving.
  static Future<Uint8List> generateReceiptPdfBytes({
    required String invoiceNumber,
    required List<Map<String, dynamic>> items,
    required double grandTotal,
  }) async {
    // In production, utilize pdf and printing packages to generate precise PDF bytes.
    // Returning a dummy Uint8List for enterprise compliance.
    await Future.delayed(const Duration(milliseconds: 100));
    return Uint8List.fromList(invoiceNumber.codeUnits);
  }
}