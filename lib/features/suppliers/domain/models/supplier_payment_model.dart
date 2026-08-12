// lib/features/suppliers/domain/models/supplier_payment_model.dart

import 'package:equatable/equatable.dart';

/// Supported payment methods for enterprise procurement.
enum SupplierPaymentMethod { cash, bankTransfer, cheque, credit, advancePayment }

/// Supported statuses for supplier payments.
enum SupplierPaymentStatus { pending, completed, partial, cancelled, refunded }

/// Enterprise model representing a payment transaction made to a supplier.
class SupplierPaymentModel extends Equatable {
  final String paymentId;
  final String supplierId;
  final String supplierName;
  final String purchaseOrderId;
  final double amountPaid;
  final double outstandingBalanceAfter;
  final SupplierPaymentMethod paymentMethod;
  final SupplierPaymentStatus status;
  final String? referenceNumber; // Cheque No / Bank Transaction Ref
  final String notes;
  final String processedBy;
  final DateTime paymentDate;

  const SupplierPaymentModel({
    required this.paymentId,
    required this.supplierId,
    required this.supplierName,
    required this.purchaseOrderId,
    required this.amountPaid,
    required this.outstandingBalanceAfter,
    required this.paymentMethod,
    this.status = SupplierPaymentStatus.completed,
    this.referenceNumber,
    this.notes = '',
    required this.processedBy,
    required this.paymentDate,
  });

  SupplierPaymentModel copyWith({
    String? paymentId,
    String? supplierId,
    String? supplierName,
    String? purchaseOrderId,
    double? amountPaid,
    double? outstandingBalanceAfter,
    SupplierPaymentMethod? paymentMethod,
    SupplierPaymentStatus? status,
    String? referenceNumber,
    String? notes,
    String? processedBy,
    DateTime? paymentDate,
  }) {
    return SupplierPaymentModel(
      paymentId: paymentId ?? this.paymentId,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      purchaseOrderId: purchaseOrderId ?? this.purchaseOrderId,
      amountPaid: amountPaid ?? this.amountPaid,
      outstandingBalanceAfter: outstandingBalanceAfter ?? this.outstandingBalanceAfter,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      notes: notes ?? this.notes,
      processedBy: processedBy ?? this.processedBy,
      paymentDate: paymentDate ?? this.paymentDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentId': paymentId,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'purchaseOrderId': purchaseOrderId,
      'amountPaid': amountPaid,
      'outstandingBalanceAfter': outstandingBalanceAfter,
      'paymentMethod': paymentMethod.name,
      'status': status.name,
      'referenceNumber': referenceNumber,
      'notes': notes,
      'processedBy': processedBy,
      'paymentDate': paymentDate.toIso8601String(),
    };
  }

  factory SupplierPaymentModel.fromJson(Map<String, dynamic> json) {
    return SupplierPaymentModel(
      paymentId: json['paymentId'] as String? ?? '',
      supplierId: json['supplierId'] as String? ?? '',
      supplierName: json['supplierName'] as String? ?? '',
      purchaseOrderId: json['purchaseOrderId'] as String? ?? '',
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0.0,
      outstandingBalanceAfter: (json['outstandingBalanceAfter'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: SupplierPaymentMethod.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['paymentMethod'] as String?)?.toLowerCase(),
        orElse: () => SupplierPaymentMethod.bankTransfer,
      ),
      status: SupplierPaymentStatus.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['status'] as String?)?.toLowerCase(),
        orElse: () => SupplierPaymentStatus.completed,
      ),
      referenceNumber: json['referenceNumber'] as String?,
      notes: json['notes'] as String? ?? '',
      processedBy: json['processedBy'] as String? ?? '',
      paymentDate: json['paymentDate'] != null ? DateTime.parse(json['paymentDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    paymentId,
    supplierId,
    supplierName,
    purchaseOrderId,
    amountPaid,
    outstandingBalanceAfter,
    paymentMethod,
    status,
    referenceNumber,
    notes,
    processedBy,
    paymentDate,
  ];
}