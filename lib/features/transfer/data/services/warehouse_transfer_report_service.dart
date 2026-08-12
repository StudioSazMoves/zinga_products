// lib/features/transfer/data/services/warehouse_transfer_report_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class WarehouseTransferReportService {
  final FirebaseFirestore _firestore;

  WarehouseTransferReportService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> fetchReport({
    required String reportType, // Daily, Weekly, Monthly, Yearly, WarehouseSummary, ProductMovement, Status, Pending, Completed
    String? filterParam,
  }) async {
    final querySnapshot = await _firestore.collection('warehouse_transfers').get();
    final allDocs = querySnapshot.docs.map((doc) {
      final data = doc.data();
      data['id'] = doc.id;
      return data;
    }).toList();

    final now = DateTime.now();

    return allDocs.where((item) {
      final dateStr = item['date']?.toString() ?? '';
      final status = item['status']?.toString() ?? '';
      final itemDate = DateTime.tryParse(dateStr) ?? now;

      switch (reportType) {
        case 'Daily':
          return dateStr == now.toIso8601String().substring(0, 10);
        case 'Weekly':
          final difference = now.difference(itemDate).inDays;
          return difference >= 0 && difference <= 7;
        case 'Monthly':
          return itemDate.year == now.year && itemDate.month == now.month;
        case 'Yearly':
          return itemDate.year == now.year;
        case 'WarehouseSummary':
          if (filterParam == null || filterParam.isEmpty) return true;
          return item['from'] == filterParam || item['to'] == filterParam;
        case 'ProductMovement':
          final List<dynamic> items = item['items'] ?? [];
          if (filterParam == null) return true;
          return items.any((i) => i['product'].toString().toLowerCase().contains(filterParam.toLowerCase()));
        case 'Status':
          return status.toLowerCase() == (filterParam ?? '').toLowerCase();
        case 'Pending':
          return status == 'Pending' || status == 'Pending Approval';
        case 'Completed':
          return status == 'Completed';
        default:
          return true;
      }
    }).toList();
  }
}