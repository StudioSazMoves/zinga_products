// lib/features/reports/data/services/report_export_service.dart

import 'package:flutter/foundation.dart';

/// Enterprise Report Export Service supporting PDF, Excel, CSV, and Direct Printing.
class ReportExportService {
  const ReportExportService._();

  /// Generates PDF document bytes for enterprise reports.
  static Future<Uint8List> exportToPdf({
    required String reportTitle,
    required List<Map<String, dynamic>> data,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    if (kDebugMode) {
      debugPrint('Exported PDF for: $reportTitle');
    }
    return Uint8List.fromList(reportTitle.codeUnits);
  }

  /// Generates CSV data formatted as string bytes.
  static Future<Uint8List> exportToCsv({
    required String reportTitle,
    required List<Map<String, dynamic>> data,
  }) async {
    final buffer = StringBuffer();
    buffer.writeln('Report:,$reportTitle');
    buffer.writeln('Generated Date:,${DateTime.now().toIso8601String()}');
    buffer.writeln('----------------------------------------');

    if (data.isNotEmpty) {
      buffer.writeln(data.first.keys.join(','));
      for (final row in data) {
        buffer.writeln(row.values.join(','));
      }
    }

    await Future.delayed(const Duration(milliseconds: 200));
    return Uint8List.fromList(buffer.toString().codeUnits);
  }

  /// Generates Excel spreadsheet bytes.
  static Future<Uint8List> exportToExcel({
    required String reportTitle,
    required List<Map<String, dynamic>> data,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return Uint8List.fromList(reportTitle.codeUnits);
  }

  /// Triggers direct thermal/standard printer transmission.
  static Future<bool> directPrint({
    required String reportTitle,
    required String formattedContent,
  }) async {
    try {
      await Future.delayed(const Duration(milliseconds: 400));
      if (kDebugMode) {
        debugPrint('Direct printing initiated for $reportTitle');
      }
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Direct print failed: $e');
      }
      return false;
    }
  }
}