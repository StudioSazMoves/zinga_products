// lib/features/transfer/data/services/warehouse_transfer_statistics_service.dart

import 'package:cloud_firestore/cloud_firestore.dart';

class WarehouseTransferStatisticsService {
  final FirebaseFirestore _firestore;

  WarehouseTransferStatisticsService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  Future<Map<String, dynamic>> fetchStatistics() async {
    final querySnapshot = await _firestore.collection('warehouse_transfers').get();
    final docs = querySnapshot.docs;

    int todaysTransfers = 0;
    int pendingTransfers = 0;
    int completedTransfers = 0;
    int cancelledTransfers = 0;
    double totalQuantityTransferred = 0.0;

    final Map<String, int> warehouseCount = {};
    final Map<String, double> productQtyCount = {};

    final todayStr = DateTime.now().toIso8601String().substring(0, 10);

    for (var doc in docs) {
      final data = doc.data();
      final date = data['date']?.toString() ?? '';
      final status = data['status']?.toString() ?? 'Pending';
      final destWarehouse = data['to']?.toString() ?? 'Unknown';
      final List<dynamic> items = data['items'] ?? [];

      if (date == todayStr) {
        todaysTransfers++;
      }

      if (status == 'Pending' || status == 'Pending Approval') {
        pendingTransfers++;
      } else if (status == 'Completed' || status == 'Approved') {
        completedTransfers++;
      } else if (status == 'Cancelled' || status == 'Rejected') {
        cancelledTransfers++;
      }

      warehouseCount[destWarehouse] = (warehouseCount[destWarehouse] ?? 0) + 1;

      for (var item in items) {
        final double qty = (item['transferQty'] as num?)?.toDouble() ?? 0.0;
        final String product = item['product']?.toString() ?? 'Unknown Product';
        totalQuantityTransferred += qty;
        productQtyCount[product] = (productQtyCount[product] ?? 0.0) + qty;
      }
    }

    String mostActiveWarehouse = 'N/A';
    int maxWCount = -1;
    warehouseCount.forEach((warehouseName, transferCount) {
      if (transferCount > maxWCount) {
        maxWCount = transferCount;
        mostActiveWarehouse = warehouseName;
      }
    });

    String mostTransferredProduct = 'N/A';
    double maxQty = -1.0;
    productQtyCount.forEach((productName, productQty) {
      if (productQty > maxQty) {
        maxQty = productQty;
        mostTransferredProduct = productName;
      }
    });

    return {
      'todaysTransfers': todaysTransfers,
      'pendingTransfers': pendingTransfers,
      'completedTransfers': completedTransfers,
      'cancelledTransfers': cancelledTransfers,
      'totalQuantityTransferred': totalQuantityTransferred,
      'mostActiveWarehouse': mostActiveWarehouse,
      'mostTransferredProduct': mostTransferredProduct,
    };
  }
}