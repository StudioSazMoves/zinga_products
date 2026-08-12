// lib/features/suppliers/domain/models/supplier_rating_model.dart

import 'package:equatable/equatable.dart';

/// Enterprise model for tracking individual supplier ratings and evaluations.
class SupplierRatingModel extends Equatable {
  final String ratingId;
  final String supplierId;
  final double qualityScore; // Out of 5.0
  final double deliveryScore; // Out of 5.0
  final double pricingScore; // Out of 5.0
  final double overallRating; // Computed average
  final String evaluatedBy;
  final String comments;
  final DateTime evaluationDate;

  const SupplierRatingModel({
    required this.ratingId,
    required this.supplierId,
    required this.qualityScore,
    required this.deliveryScore,
    required this.pricingScore,
    required this.overallRating,
    required this.evaluatedBy,
    this.comments = '',
    required this.evaluationDate,
  });

  SupplierRatingModel copyWith({
    String? ratingId,
    String? supplierId,
    double? qualityScore,
    double? deliveryScore,
    double? pricingScore,
    double? overallRating,
    String? evaluatedBy,
    String? comments,
    DateTime? evaluationDate,
  }) {
    return SupplierRatingModel(
      ratingId: ratingId ?? this.ratingId,
      supplierId: supplierId ?? this.supplierId,
      qualityScore: qualityScore ?? this.qualityScore,
      deliveryScore: deliveryScore ?? this.deliveryScore,
      pricingScore: pricingScore ?? this.pricingScore,
      overallRating: overallRating ?? this.overallRating,
      evaluatedBy: evaluatedBy ?? this.evaluatedBy,
      comments: comments ?? this.comments,
      evaluationDate: evaluationDate ?? this.evaluationDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ratingId': ratingId,
      'supplierId': supplierId,
      'qualityScore': qualityScore,
      'deliveryScore': deliveryScore,
      'pricingScore': pricingScore,
      'overallRating': overallRating,
      'evaluatedBy': evaluatedBy,
      'comments': comments,
      'evaluationDate': evaluationDate.toIso8601String(),
    };
  }

  factory SupplierRatingModel.fromJson(Map<String, dynamic> json) {
    return SupplierRatingModel(
      ratingId: json['ratingId'] as String? ?? '',
      supplierId: json['supplierId'] as String? ?? '',
      qualityScore: (json['qualityScore'] as num?)?.toDouble() ?? 0.0,
      deliveryScore: (json['deliveryScore'] as num?)?.toDouble() ?? 0.0,
      pricingScore: (json['pricingScore'] as num?)?.toDouble() ?? 0.0,
      overallRating: (json['overallRating'] as num?)?.toDouble() ?? 0.0,
      evaluatedBy: json['evaluatedBy'] as String? ?? '',
      comments: json['comments'] as String? ?? '',
      evaluationDate: json['evaluationDate'] != null ? DateTime.parse(json['evaluationDate'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    ratingId,
    supplierId,
    qualityScore,
    deliveryScore,
    pricingScore,
    overallRating,
    evaluatedBy,
    comments,
    evaluationDate,
  ];
}