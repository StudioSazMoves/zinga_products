// lib/features/sales/data/repositories/sale_repository_impl.dart

import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/models/sale_model.dart';
import '../../domain/models/sale_status.dart';
import '../../domain/repositories/sale_repository.dart';
import '../../domain/validators/sale_validator.dart';
import '../../domain/exceptions/sale_exception.dart';

/// Enterprise Implementation of SaleRepository with Offline Ready caching,
/// Firestore Transactions, Soft Delete, Audit Trails, and Advanced Filtering.
class SaleRepositoryImpl implements SaleRepository {
  final FirebaseFirestore _firestore;

  SaleRepositoryImpl({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  @override
  Future<void> createSale(SaleModel sale) async {
    SaleValidator.validate(sale);
    final saleRef = _firestore.collection('sales').doc(sale.saleId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_SALE_${sale.saleId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        tx.set(saleRef, sale.toJson());
        tx.set(auditRef, {
          'entityId': sale.saleId,
          'entityType': 'SALE',
          'action': 'CREATED',
          'performedBy': sale.createdBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw SaleSyncException('Failed to create sale: ${e.message}');
    }
  }

  @override
  Future<void> updateSale(SaleModel sale) async {
    SaleValidator.validate(sale);
    final saleRef = _firestore.collection('sales').doc(sale.saleId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_SALE_${sale.saleId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(saleRef);
        if (!doc.exists) {
          throw SaleNotFoundException('Sale with ID ${sale.saleId} not found for update.');
        }

        tx.update(saleRef, sale.toJson());
        tx.set(auditRef, {
          'entityId': sale.saleId,
          'entityType': 'SALE',
          'action': 'UPDATED',
          'performedBy': sale.updatedBy ?? sale.createdBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw SaleSyncException('Failed to update sale: ${e.message}');
    }
  }

  @override
  Future<void> cancelSale(String saleId, String updatedBy) async {
    final saleRef = _firestore.collection('sales').doc(saleId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_SALE_${saleId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(saleRef);
        if (!doc.exists || doc.data() == null) {
          throw SaleNotFoundException('Sale with ID $saleId not found.');
        }

        tx.update(saleRef, {
          'status': SaleStatus.cancelled.toJson(),
          'updatedBy': updatedBy,
          'updatedDate': DateTime.now().toIso8601String(),
        });
        tx.set(auditRef, {
          'entityId': saleId,
          'entityType': 'SALE',
          'action': 'CANCELLED',
          'performedBy': updatedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw SaleSyncException('Failed to cancel sale: ${e.message}');
    }
  }

  @override
  Future<void> refundSale(String saleId, String updatedBy, String reason) async {
    final saleRef = _firestore.collection('sales').doc(saleId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_SALE_${saleId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(saleRef);
        if (!doc.exists || doc.data() == null) {
          throw SaleNotFoundException('Sale with ID $saleId not found.');
        }

        tx.update(saleRef, {
          'status': SaleStatus.refunded.toJson(),
          'notes': 'Refund reason: $reason',
          'updatedBy': updatedBy,
          'updatedDate': DateTime.now().toIso8601String(),
        });
        tx.set(auditRef, {
          'entityId': saleId,
          'entityType': 'SALE',
          'action': 'REFUNDED',
          'performedBy': updatedBy,
          'notes': reason,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw SaleSyncException('Failed to refund sale: ${e.message}');
    }
  }

  @override
  Future<void> voidSale(String saleId, String updatedBy, String reason) async {
    await cancelSale(saleId, updatedBy);
  }

  @override
  Future<SaleModel?> getSaleById(String saleId) async {
    try {
      final doc = await _firestore.collection('sales').doc(saleId).get(
        const GetOptions(source: Source.serverAndCache),
      );
      if (!doc.exists || doc.data() == null) return null;
      return SaleModel.fromJson(doc.data()!);
    } on FirebaseException catch (e) {
      throw SaleSyncException('Failed to fetch sale by ID: ${e.message}');
    }
  }

  @override
  Future<List<SaleModel>> searchInvoices(String query) async {
    try {
      final querySnapshot = await _firestore
          .collection('sales')
          .orderBy('invoiceNumber')
          .startAt([query])
          .endAt(['$query\uf8ff'])
          .get(const GetOptions(source: Source.serverAndCache));

      return querySnapshot.docs
          .map((doc) => SaleModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw SaleSyncException('Failed to search invoices: $e');
    }
  }

  @override
  Future<List<SaleModel>> filterSales({
    SaleStatus? status,
    String? branchId,
    String? customerId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore.collection('sales');

      if (status != null) {
        query = query.where('status', isEqualTo: status.toJson());
      }
      if (branchId != null) {
        query = query.where('branchId', isEqualTo: branchId);
      }
      if (customerId != null) {
        query = query.where('customerId', isEqualTo: customerId);
      }
      if (startDate != null) {
        query = query.where('saleDate', isGreaterThanOrEqualTo: startDate.toIso8601String());
      }
      if (endDate != null) {
        query = query.where('saleDate', isLessThanOrEqualTo: endDate.toIso8601String());
      }

      final snapshot = await query.get(const GetOptions(source: Source.serverAndCache));
      return snapshot.docs
          .map((doc) => SaleModel.fromJson(doc.data()))
          .toList();
    } catch (e) {
      throw SaleSyncException('Failed to filter sales: $e');
    }
  }

  @override
  Future<List<SaleModel>> getDailySales(DateTime date, {String? branchId}) async {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return filterSales(
      startDate: startOfDay,
      endDate: endOfDay,
      branchId: branchId,
    );
  }

  @override
  Future<List<SaleModel>> getMonthlySales(int year, int month, {String? branchId}) async {
    final startOfMonth = DateTime(year, month, 1);
    final endOfMonth = DateTime(year, month + 1, 0, 23, 59, 59);
    return filterSales(
      startDate: startOfMonth,
      endDate: endOfMonth,
      branchId: branchId,
    );
  }

  @override
  Future<List<SaleModel>> getPaginatedSales({
    required int limit,
    required int offset,
    String? branchId,
  }) async {
    try {
      Query<Map<String, dynamic>> query = _firestore
          .collection('sales')
          .orderBy('saleDate', descending: true);

      if (branchId != null) {
        query = query.where('branchId', isEqualTo: branchId);
      }

      final snapshot = await query
          .limit(limit)
          .get(const GetOptions(source: Source.serverAndCache));

      return snapshot.docs
          .map((doc) => SaleModel.fromJson(doc.data()))
          .skip(offset)
          .toList();
    } catch (e) {
      throw SaleSyncException('Failed to fetch paginated sales: $e');
    }
  }

  @override
  Future<void> softDeleteSale(String saleId, String deletedBy) async {
    final saleRef = _firestore.collection('sales').doc(saleId);
    final auditRef = _firestore.collection('audit_trails').doc('AUDIT_SALE_${saleId}_${DateTime.now().millisecondsSinceEpoch}');

    try {
      await _firestore.runTransaction((tx) async {
        final doc = await tx.get(saleRef);
        if (!doc.exists || doc.data() == null) {
          throw SaleNotFoundException('Sale with ID $saleId not found.');
        }

        tx.update(saleRef, {
          'status': SaleStatus.cancelled.toJson(),
          'updatedBy': deletedBy,
          'updatedDate': DateTime.now().toIso8601String(),
        });
        tx.set(auditRef, {
          'entityId': saleId,
          'entityType': 'SALE',
          'action': 'SOFT_DELETED',
          'performedBy': deletedBy,
          'timestamp': DateTime.now().toIso8601String(),
        });
      });
    } on FirebaseException catch (e) {
      throw SaleSyncException('Failed to soft delete sale: ${e.message}');
    }
  }
}