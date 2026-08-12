// lib/features/purchase_orders/domain/models/purchase_order_model.dart

import 'package:equatable/equatable.dart';
import 'purchase_order_status.dart';
import 'purchase_order_constants.dart';
import 'purchase_order_item_model.dart';

/// Master Enterprise Purchase Order Model for ZINGA PRODUCTS.
class PurchaseOrderModel extends Equatable {
  final String poId;
  final String poNumber;
  final String supplierId;
  final String supplierName;
  final PurchaseOrderStatus status;
  final List<PurchaseOrderItemModel> items;
  final String currency;
  final String paymentTerms;
  final DateTime orderDate;
  final DateTime expectedDeliveryDate;
  final String notes;
  final String createdBy;
  final String? approvedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const PurchaseOrderModel({
    required this.poId,
    required this.poNumber,
    required this.supplierId,
    required this.supplierName,
    this.status = PurchaseOrderStatus.draft,
    required this.items,
    this.currency = PurchaseOrderConstants.defaultCurrency,
    this.paymentTerms = PurchaseOrderConstants.defaultPaymentTerms,
    required this.orderDate,
    required this.expectedDeliveryDate,
    this.notes = '',
    required this.createdBy,
    this.approvedBy,
    required this.createdDate,
    this.updatedDate,
  });

  /// Computes the grand total for the entire Purchase Order.
  double get grandTotal {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }

  PurchaseOrderModel copyWith({
    String? poId,
    String? poNumber,
    String? supplierId,
    String? supplierName,
    PurchaseOrderStatus? status,
    List<PurchaseOrderItemModel>? items,
    String? currency,
    String? paymentTerms,
    DateTime? orderDate,
    DateTime? expectedDeliveryDate,
    String? notes,
    String? createdBy,
    String? approvedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return PurchaseOrderModel(
      poId: poId ?? this.poId,
      poNumber: poNumber ?? this.poNumber,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      status: status ?? this.status,
      items: items ?? this.items,
      currency: currency ?? this.currency,
      paymentTerms: paymentTerms ?? this.paymentTerms,
      orderDate: orderDate ?? this.orderDate,
      expectedDeliveryDate: expectedDeliveryDate ?? this.expectedDeliveryDate,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      approvedBy: approvedBy ?? this.approvedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'poId': poId,
      'poNumber': poNumber,
      'supplierId': supplierId,
      'supplierName': supplierName,
      'status': status.toJson(),
      'items': items.map((i) => i.toJson()).toList(),
      'currency': currency,
      'paymentTerms': paymentTerms,
      'orderDate': orderDate.toIso8601String(),
      'expectedDeliveryDate': expectedDeliveryDate.toIso8601String(),
      'notes': notes,
      'createdBy': createdBy,
      'approvedBy': approvedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory PurchaseOrderModel.fromJson(Map<String, dynamic> json) {
    return PurchaseOrderModel(
      poId: json['poId'] as String? ?? '',
      poNumber: json['poNumber'] as String? ?? '',
      supplierId: json['supplierId'] as String? ?? '',
      supplierName: json['supplierName'] as String? ?? '',
      status: json['status'] != null ? PurchaseOrderStatus.fromJson(json['status'] as String) : PurchaseOrderStatus.draft,
      items: (json['items'] as List<dynamic>?)
          ?.map((i) => PurchaseOrderItemModel.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
      currency: json['currency'] as String? ?? PurchaseOrderConstants.defaultCurrency,
      paymentTerms: json['paymentTerms'] as String? ?? PurchaseOrderConstants.defaultPaymentTerms,
      orderDate: json['orderDate'] != null ? DateTime.parse(json['orderDate'] as String) : DateTime.now(),
      expectedDeliveryDate: json['expectedDeliveryDate'] != null
          ? DateTime.parse(json['expectedDeliveryDate'] as String)
          : DateTime.now().add(const Duration(days: 7)),
      notes: json['notes'] as String? ?? '',
      createdBy: json['createdBy'] as String? ?? '',
      approvedBy: json['approvedBy'] as String?,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
    poId,
    poNumber,
    supplierId,
    supplierName,
    status,
    items,
    currency,
    paymentTerms,
    orderDate,
    expectedDeliveryDate,
    notes,
    createdBy,
    approvedBy,
    createdDate,
    updatedDate,
  ];
}