// lib/features/suppliers/data/services/supplier_statistics_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/supplier_performance_model.dart';
import '../../domain/exceptions/supplier_exception.dart';

/// Enterprise Analytics Service for Supplier Performance & Procurement Metrics.
class SupplierStatisticsService {
  final FirebaseFirestore _firestore;

  SupplierStatisticsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Retrieves performance metrics for a specific supplier.
  Future<SupplierPerformanceModel?> getSupplierPerformance(String supplierId) async {
    try {
      final doc = await _firestore.collection('supplier_performance').doc(supplierId).get();
      if (doc.exists && doc.data() != null) {
        return SupplierPerformanceModel.fromJson(doc.data()!);
      }
      return null;
    } catch (e) {
      throw SupplierException('Failed to fetch supplier performance: $e');
    }
  }

  /// Computes monthly purchase expenditure trends for a given year.
  Future<Map<int, double>> getMonthlyPurchaseAnalysis(int year) async {
    try {
      final startDate = DateTime(year, 1, 1);
      final endDate = DateTime(year, 12, 31, 23, 59, 59);

      final snapshot = await _firestore
          .collection('purchase_orders')
          .where('orderDate', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('orderDate', isLessThanOrEqualTo: endDate.toIso8601String())
          .get();

      final Map<int, double> monthlyTotals = {for (var i = 1; i <= 12; i++) i: 0.0};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final dateStr = data['orderDate'] as String?;
        final items = data['items'] as List<dynamic>? ?? [];

        if (dateStr != null) {
          final date = DateTime.tryParse(dateStr);
          if (date != null) {
            double orderTotal = 0.0;
            for (final item in items) {
              final qty = (item['quantityOrdered'] as num?)?.toDouble() ?? 0.0;
              final price = (item['unitPrice'] as num?)?.toDouble() ?? 0.0;
              orderTotal += (qty * price);
            }
            monthlyTotals[date.month] = (monthlyTotals[date.month] ?? 0.0) + orderTotal;
          }
        }
      }

      return monthlyTotals;
    } catch (e) {
      throw SupplierException('Failed to calculate monthly purchase analysis: $e');
    }
  }
}