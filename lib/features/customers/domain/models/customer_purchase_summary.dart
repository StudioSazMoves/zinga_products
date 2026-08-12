// lib/features/customers/domain/models/customer_purchase_summary.dart

import 'package:equatable/equatable.dart';

/// Enterprise model for summarizing a customer's total purchase behavior.
/// Essential for CRM Analytics and VIP segmentation.
class CustomerPurchaseSummary extends Equatable {
  final String customerId;
  final double totalSpent;
  final int totalOrders;
  final double averageOrderValue;
  final DateTime? firstPurchaseDate;
  final DateTime? lastPurchaseDate;
  final String? favoriteCategory;

  const CustomerPurchaseSummary({
    required this.customerId,
    this.totalSpent = 0.0,
    this.totalOrders = 0,
    this.averageOrderValue = 0.0,
    this.firstPurchaseDate,
    this.lastPurchaseDate,
    this.favoriteCategory,
  });

  CustomerPurchaseSummary copyWith({
    String? customerId,
    double? totalSpent,
    int? totalOrders,
    double? averageOrderValue,
    DateTime? firstPurchaseDate,
    DateTime? lastPurchaseDate,
    String? favoriteCategory,
  }) {
    return CustomerPurchaseSummary(
      customerId: customerId ?? this.customerId,
      totalSpent: totalSpent ?? this.totalSpent,
      totalOrders: totalOrders ?? this.totalOrders,
      averageOrderValue: averageOrderValue ?? this.averageOrderValue,
      firstPurchaseDate: firstPurchaseDate ?? this.firstPurchaseDate,
      lastPurchaseDate: lastPurchaseDate ?? this.lastPurchaseDate,
      favoriteCategory: favoriteCategory ?? this.favoriteCategory,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'totalSpent': totalSpent,
      'totalOrders': totalOrders,
      'averageOrderValue': averageOrderValue,
      'firstPurchaseDate': firstPurchaseDate?.toIso8601String(),
      'lastPurchaseDate': lastPurchaseDate?.toIso8601String(),
      'favoriteCategory': favoriteCategory,
    };
  }

  factory CustomerPurchaseSummary.fromJson(Map<String, dynamic> json) {
    return CustomerPurchaseSummary(
      customerId: json['customerId'] as String? ?? '',
      totalSpent: (json['totalSpent'] as num?)?.toDouble() ?? 0.0,
      totalOrders: json['totalOrders'] as int? ?? 0,
      averageOrderValue: (json['averageOrderValue'] as num?)?.toDouble() ?? 0.0,
      firstPurchaseDate: json['firstPurchaseDate'] != null
          ? DateTime.tryParse(json['firstPurchaseDate'] as String)
          : null,
      lastPurchaseDate: json['lastPurchaseDate'] != null
          ? DateTime.tryParse(json['lastPurchaseDate'] as String)
          : null,
      favoriteCategory: json['favoriteCategory'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    customerId,
    totalSpent,
    totalOrders,
    averageOrderValue,
    firstPurchaseDate,
    lastPurchaseDate,
    favoriteCategory,
  ];
}