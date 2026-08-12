// lib/features/sales/domain/repositories/sale_repository.dart

import '../models/sale_model.dart';
import '../models/sale_status.dart';

/// Abstract Enterprise Repository contract for Sales and Invoicing.
abstract class SaleRepository {
  Future<void> createSale(SaleModel sale);

  Future<void> updateSale(SaleModel sale);

  Future<void> cancelSale(String saleId, String updatedBy);

  Future<void> refundSale(String saleId, String updatedBy, String reason);

  Future<void> voidSale(String saleId, String updatedBy, String reason);

  Future<SaleModel?> getSaleById(String saleId);

  Future<List<SaleModel>> searchInvoices(String query);

  Future<List<SaleModel>> filterSales({
    SaleStatus? status,
    String? branchId,
    String? customerId,
    DateTime? startDate,
    DateTime? endDate,
  });

  Future<List<SaleModel>> getDailySales(DateTime date, {String? branchId});

  Future<List<SaleModel>> getMonthlySales(int year, int month, {String? branchId});

  Future<List<SaleModel>> getPaginatedSales({
    required int limit,
    required int offset,
    String? branchId,
  });

  Future<void> softDeleteSale(String saleId, String deletedBy);
}