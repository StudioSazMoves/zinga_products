// lib/features/products/domain/models/tracking/expiry_model.dart

import 'package:equatable/equatable.dart';

/// Manages Manufacturing and Expiry lifecycles for perishable goods.
class ExpiryModel extends Equatable {
  final DateTime manufacturingDate;
  final DateTime expiryDate;
  final int? shelfLifeMonths; // Important for Herbal Products

  const ExpiryModel({
    required this.manufacturingDate,
    required this.expiryDate,
    this.shelfLifeMonths,
  });

  /// Checks if the product is currently expired
  bool get isExpired => DateTime.now().isAfter(expiryDate);

  /// Gets the remaining days until expiration
  int get daysToExpiry => expiryDate.difference(DateTime.now()).inDays;

  ExpiryModel copyWith({
    DateTime? manufacturingDate,
    DateTime? expiryDate,
    int? shelfLifeMonths,
  }) {
    return ExpiryModel(
      manufacturingDate: manufacturingDate ?? this.manufacturingDate,
      expiryDate: expiryDate ?? this.expiryDate,
      shelfLifeMonths: shelfLifeMonths ?? this.shelfLifeMonths,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'manufacturingDate': manufacturingDate.toIso8601String(),
      'expiryDate': expiryDate.toIso8601String(),
      'shelfLifeMonths': shelfLifeMonths,
    };
  }

  factory ExpiryModel.fromJson(Map<String, dynamic> json) {
    return ExpiryModel(
      manufacturingDate: DateTime.parse(json['manufacturingDate'] as String),
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      shelfLifeMonths: json['shelfLifeMonths'] as int?,
    );
  }

  @override
  List<Object?> get props => [manufacturingDate, expiryDate, shelfLifeMonths];
}