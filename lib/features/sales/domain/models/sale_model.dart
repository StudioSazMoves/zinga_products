// lib/features/sales/domain/models/sale_model.dart

import 'package:equatable/equatable.dart';
import 'sale_status.dart';
import 'sale_constants.dart';
import 'sale_item_model.dart';

/// Master Enterprise Sale (Invoice) Model for ZINGA PRODUCTS Herbal Manufacturing.
class SaleModel extends Equatable {
  final String saleId;
  final String invoiceNumber;
  final String customerId;
  final String cashierId;
  final String branchId;
  final String warehouseId;
  final DateTime saleDate;
  final double subTotal;
  final double discount;
  final double tax;
  final double grandTotal;
  final double paidAmount;
  final double balance;
  final String paymentMethod;
  final SaleStatus status;
  final List<SaleItemModel> items;
  final String notes;
  final String createdBy;
  final String? updatedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const SaleModel({
    required this.saleId,
    required this.invoiceNumber,
    required this.customerId,
    required this.cashierId,
    required this.branchId,
    required this.warehouseId,
    required this.saleDate,
    required this.subTotal,
    this.discount = SaleConstants.defaultDiscount,
    this.tax = SaleConstants.defaultTaxRate,
    required this.grandTotal,
    required this.paidAmount,
    required this.balance,
    this.paymentMethod = SaleConstants.defaultPaymentMethod,
    this.status = SaleStatus.draft,
    required this.items,
    this.notes = '',
    required this.createdBy,
    this.updatedBy,
    required this.createdDate,
    this.updatedDate,
  });

  SaleModel copyWith({
    String? saleId,
    String? invoiceNumber,
    String? customerId,
    String? cashierId,
    String? branchId,
    String? warehouseId,
    DateTime? saleDate,
    double? subTotal,
    double? discount,
    double? tax,
    double? grandTotal,
    double? paidAmount,
    double? balance,
    String? paymentMethod,
    SaleStatus? status,
    List<SaleItemModel>? items,
    String? notes,
    String? createdBy,
    String? updatedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return SaleModel(
      saleId: saleId ?? this.saleId,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      customerId: customerId ?? this.customerId,
      cashierId: cashierId ?? this.cashierId,
      branchId: branchId ?? this.branchId,
      warehouseId: warehouseId ?? this.warehouseId,
      saleDate: saleDate ?? this.saleDate,
      subTotal: subTotal ?? this.subTotal,
      discount: discount ?? this.discount,
      tax: tax ?? this.tax,
      grandTotal: grandTotal ?? this.grandTotal,
      paidAmount: paidAmount ?? this.paidAmount,
      balance: balance ?? this.balance,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      status: status ?? this.status,
      items: items ?? this.items,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      updatedBy: updatedBy ?? this.updatedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'saleId': saleId,
      'invoiceNumber': invoiceNumber,
      'customerId': customerId,
      'cashierId': cashierId,
      'branchId': branchId,
      'warehouseId': warehouseId,
      'saleDate': saleDate.toIso8601String(),
      'subTotal': subTotal,
      'discount': discount,
      'tax': tax,
      'grandTotal': grandTotal,
      'paidAmount': paidAmount,
      'balance': balance,
      'paymentMethod': paymentMethod,
      'status': status.toJson(),
      'items': items.map((i) => i.toJson()).toList(),
      'notes': notes,
      'createdBy': createdBy,
      'updatedBy': updatedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory SaleModel.fromJson(Map<String, dynamic> json) {
    return SaleModel(
      saleId: json['saleId'] as String? ?? '',
      invoiceNumber: json['invoiceNumber'] as String? ?? '',
      customerId: json['customerId'] as String? ?? '',
      cashierId: json['cashierId'] as String? ?? '',
      branchId: json['branchId'] as String? ?? '',
      warehouseId: json['warehouseId'] as String? ?? '',
      saleDate: json['saleDate'] != null
          ? DateTime.parse(json['saleDate'] as String)
          : DateTime.now(),
      subTotal: (json['subTotal'] as num?)?.toDouble() ?? 0.0,
      discount: (json['discount'] as num?)?.toDouble() ?? SaleConstants.defaultDiscount,
      tax: (json['tax'] as num?)?.toDouble() ?? SaleConstants.defaultTaxRate,
      grandTotal: (json['grandTotal'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0.0,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['paymentMethod'] as String? ?? SaleConstants.defaultPaymentMethod,
      status: json['status'] != null
          ? SaleStatus.fromJson(json['status'] as String)
          : SaleStatus.draft,
      items: (json['items'] as List<dynamic>?)
          ?.map((i) => SaleItemModel.fromJson(i as Map<String, dynamic>))
          .toList() ??
          [],
      notes: json['notes'] as String? ?? '',
      createdBy: json['createdBy'] as String? ?? '',
      updatedBy: json['updatedBy'] as String?,
      createdDate: json['createdDate'] != null
          ? DateTime.parse(json['createdDate'] as String)
          : DateTime.now(),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : null,
    );
  }

  @override
  List<Object?> get props => [
    saleId,
    invoiceNumber,
    customerId,
    cashierId,
    branchId,
    warehouseId,
    saleDate,
    subTotal,
    discount,
    tax,
    grandTotal,
    paidAmount,
    balance,
    paymentMethod,
    status,
    items,
    notes,
    createdBy,
    updatedBy,
    createdDate,
    updatedDate,
  ];
}