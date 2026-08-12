// lib/features/transfer/data/services/warehouse_transfer_print_service.dart

import 'dart:typed_data';
import 'package:printing/printing.dart';
import 'warehouse_transfer_pdf_service.dart';

class WarehouseTransferPrintService {
  final WarehouseTransferPdfService _pdfService;

  WarehouseTransferPrintService({WarehouseTransferPdfService? pdfService})
      : _pdfService = pdfService ?? WarehouseTransferPdfService();

  Future<void> printTransferDocument(Map<String, dynamic> transferData) async {
    final Uint8List pdfBytes = await _pdfService.generateTransferPdf(transferData);
    await Printing.layoutPdf(
      onLayout: (format) async => pdfBytes,
      name: 'Warehouse_Transfer_${transferData['id'] ?? 'Doc'}',
    );
  }
}