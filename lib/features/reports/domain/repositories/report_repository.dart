// lib/features/reports/domain/repositories/report_repository.dart

import '../models/report_filter_model.dart';

/// Enterprise repository contract for fetching structured analytics and report datasets.
abstract class ReportRepository {
  Future<List<Map<String, dynamic>>> fetchReportData(ReportFilterModel filter);
  Future<Map<String, dynamic>> fetchExecutiveKPIs(DateTime startDate, DateTime endDate);
}