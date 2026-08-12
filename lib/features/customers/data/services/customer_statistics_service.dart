// lib/features/customers/data/services/customer_statistics_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/customer_purchase_summary.dart';
import '../../domain/exceptions/customer_exception.dart';

/// Enterprise Service dedicated to Customer Analytics and Business Intelligence.
class CustomerStatisticsService {
  final FirebaseFirestore _firestore;

  CustomerStatisticsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Retrieves the top customers based on total spent amount.
  /// Used for VIP targeting and reward programs.
  Future<List<CustomerPurchaseSummary>> getTopCustomers({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('customer_purchase_summaries')
          .orderBy('totalSpent', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => CustomerPurchaseSummary.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw CustomerException('Failed to fetch top customers: $e');
    }
  }

  /// Calculates the total number of VIP Customers using Firestore Count API (Cost Efficient).
  Future<int> getVipCustomersCount() async {
    try {
      final query = _firestore
          .collection('customers')
          .where('customerGroup', isEqualTo: 'VIP');

      final snapshot = await query.count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      throw CustomerException('Failed to count VIP customers: $e');
    }
  }

  /// Calculates the total number of Inactive/Suspended Customers.
  Future<int> getInactiveCustomersCount() async {
    try {
      final query = _firestore
          .collection('customers')
          .where('status', whereIn: ['inactive', 'suspended', 'blacklisted']);

      final snapshot = await query.count().get();
      return snapshot.count ?? 0;
    } catch (e) {
      throw CustomerException('Failed to count inactive customers: $e');
    }
  }

  /// Retrieves aggregated monthly customer growth (new registrations) for a specific year.
  /// Returns a map of Month (1-12) to Customer Count.
  Future<Map<int, int>> getMonthlyCustomerGrowth(int year) async {
    try {
      final startDate = DateTime(year, 1, 1);
      final endDate = DateTime(year, 12, 31, 23, 59, 59);

      final snapshot = await _firestore
          .collection('customers')
          .where('createdDate', isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('createdDate', isLessThanOrEqualTo: endDate.toIso8601String())
          .get();

      final Map<int, int> monthlyGrowth = {for (var i = 1; i <= 12; i++) i: 0};

      for (var doc in snapshot.docs) {
        final dateStr = doc.data()['createdDate'] as String?;
        if (dateStr != null) {
          final date = DateTime.tryParse(dateStr);
          if (date != null) {
            monthlyGrowth[date.month] = (monthlyGrowth[date.month] ?? 0) + 1;
          }
        }
      }

      return monthlyGrowth;
    } catch (e) {
      throw CustomerException('Failed to calculate monthly growth: $e');
    }
  }
}