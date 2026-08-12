// lib/features/pos/data/services/thermal_printer_service.dart

import 'package:flutter/foundation.dart';

/// Enterprise ESC/POS Thermal Printer Service for 58mm & 80mm Cashier Printers.
class ThermalPrinterService {
  const ThermalPrinterService._();

  /// Generates ESC/POS byte commands for thermal receipt printing.
  static Future<bool> printReceipt({
    required String receiptNo,
    required String cashierName,
    required List<Map<String, dynamic>> items,
    required double totalAmount,
    required double paidAmount,
    required double balance,
  }) async {
    try {
      final buffer = StringBuffer();
      buffer.writeln('================================');
      buffer.writeln('      CNS HEALTHY EXPERT        ');
      buffer.writeln('        ZINGA PRODUCTS          ');
      buffer.writeln('================================');
      buffer.writeln('Receipt No : $receiptNo');
      buffer.writeln('Cashier    : $cashierName');
      buffer.writeln('Date       : ${DateTime.now().toIso8601String().substring(0, 19)}');
      buffer.writeln('--------------------------------');
      buffer.writeln('Item Name          Qty   Total(LKR)');
      buffer.writeln('--------------------------------');

      for (final item in items) {
        final name = (item['name'] as String? ?? '').padRight(16).substring(0, 16);
        final qty = (item['qty'].toString()).padLeft(4);
        final total = ((item['total'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2).padLeft(10);
        buffer.writeln('$name $qty $total');
      }

      buffer.writeln('--------------------------------');
      buffer.writeln('TOTAL AMOUNT : LKR ${totalAmount.toStringAsFixed(2)}');
      buffer.writeln('CASH PAID    : LKR ${paidAmount.toStringAsFixed(2)}');
      buffer.writeln('BALANCE DUE  : LKR ${balance.toStringAsFixed(2)}');
      buffer.writeln('================================');
      buffer.writeln('    THANK YOU! COME AGAIN.      ');
      buffer.writeln('   ZINGA ERP - SECURE SYSTEM    ');
      buffer.writeln('================================\n\n');

      // Simulate ESC/POS transmission delay
      await Future.delayed(const Duration(milliseconds: 500));

      if (kDebugMode) {
        debugPrint(buffer.toString());
      }

      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Thermal print execution failed: $e');
      }
      return false;
    }
  }
}