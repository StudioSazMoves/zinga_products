// lib/features/suppliers/domain/models/payment_terms_model.dart

import 'package:equatable/equatable.dart';

/// Defines enterprise payment terms for suppliers (e.g., Net 30, Cash on Delivery).
class PaymentTermsModel extends Equatable {
  final String termId;
  final String termName;
  final int creditDays;
  final double earlyPaymentDiscountPercentage;
  final int discountDaysLimit;
  final bool isDefault;

  const PaymentTermsModel({
    required this.termId,
    required this.termName,
    this.creditDays = 30,
    this.earlyPaymentDiscountPercentage = 0.0,
    this.discountDaysLimit = 0,
    this.isDefault = false,
  });

  PaymentTermsModel copyWith({
    String? termId,
    String? termName,
    int? creditDays,
    double? earlyPaymentDiscountPercentage,
    int? discountDaysLimit,
    bool? isDefault,
  }) {
    return PaymentTermsModel(
      termId: termId ?? this.termId,
      termName: termName ?? this.termName,
      creditDays: creditDays ?? this.creditDays,
      earlyPaymentDiscountPercentage: earlyPaymentDiscountPercentage ?? this.earlyPaymentDiscountPercentage,
      discountDaysLimit: discountDaysLimit ?? this.discountDaysLimit,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'termId': termId,
      'termName': termName,
      'creditDays': creditDays,
      'earlyPaymentDiscountPercentage': earlyPaymentDiscountPercentage,
      'discountDaysLimit': discountDaysLimit,
      'isDefault': isDefault,
    };
  }

  factory PaymentTermsModel.fromJson(Map<String, dynamic> json) {
    return PaymentTermsModel(
      termId: json['termId'] as String? ?? '',
      termName: json['termName'] as String? ?? '',
      creditDays: json['creditDays'] as int? ?? 30,
      earlyPaymentDiscountPercentage: (json['earlyPaymentDiscountPercentage'] as num?)?.toDouble() ?? 0.0,
      discountDaysLimit: json['discountDaysLimit'] as int? ?? 0,
      isDefault: json['isDefault'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    termId,
    termName,
    creditDays,
    earlyPaymentDiscountPercentage,
    discountDaysLimit,
    isDefault,
  ];
}