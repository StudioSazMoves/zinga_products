// lib/features/sales/domain/models/sale_payment_model.dart

import 'package:equatable/equatable.dart';
import 'sale_constants.dart';

/// Encapsulates individual payment transactions associated with a sale invoice.
class SalePaymentModel extends Equatable {
  final String paymentId;
  final String saleId;
  final double amountPaid;
  final String paymentMethod; // e.g., Cash, Credit Card, Bank Transfer
  final String referenceNumber;
  final DateTime paymentDate;
  final String receivedBy;

  const SalePaymentModel({
    required this.paymentId,
    required this.saleId,
    required this.amountPaid,
    this.paymentMethod = SaleConstants.defaultPaymentMethod,
    this.referenceNumber = '',
    required this.paymentDate,
    required this.receivedBy,
  });

  SalePaymentModel copyWith({
    String? paymentId,
    String? saleId,
    double? amountPaid,
    String? paymentMethod,
    String? referenceNumber,
    DateTime? paymentDate,
    String? receivedBy,
  }) {
    return SalePaymentModel(
      paymentId: paymentId ?? this.paymentId,
      saleId: saleId ?? this.saleId,
      amountPaid: amountPaid ?? this.amountPaid,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      paymentDate: paymentDate ?? this.paymentDate,
      receivedBy: receivedBy ?? this.receivedBy,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'paymentId': paymentId,
      'saleId': saleId,
      'amountPaid': amountPaid,
      'paymentMethod': paymentMethod,
      'referenceNumber': referenceNumber,
      'paymentDate': paymentDate.toIso8601String(),
      'receivedBy': receivedBy,
    };
  }

  factory SalePaymentModel.fromJson(Map<String, dynamic> json) {
    return SalePaymentModel(
      paymentId: json['paymentId'] as String? ?? '',
      saleId: json['saleId'] as String? ?? '',
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0.0,
      paymentMethod: json['paymentMethod'] as String? ?? SaleConstants.defaultPaymentMethod,
      referenceNumber: json['referenceNumber'] as String? ?? '',
      paymentDate: json['paymentDate'] != null
          ? DateTime.parse(json['paymentDate'] as String)
          : DateTime.now(),
      receivedBy: json['receivedBy'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    paymentId,
    saleId,
    amountPaid,
    paymentMethod,
    referenceNumber,
    paymentDate,
    receivedBy,
  ];
}