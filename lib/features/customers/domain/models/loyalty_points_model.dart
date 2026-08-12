// lib/features/customers/domain/models/loyalty_points_model.dart

import 'package:equatable/equatable.dart';

/// Defines enterprise reward tiers for customers.
enum RewardLevel { standard, bronze, silver, gold, vip }

/// Enterprise model for managing customer loyalty points and VIP status.
class LoyaltyPointsModel extends Equatable {
  final String customerId;
  final double currentPoints;
  final double lifetimePoints;
  final RewardLevel rewardLevel;
  final DateTime updatedDate;

  const LoyaltyPointsModel({
    required this.customerId,
    this.currentPoints = 0.0,
    this.lifetimePoints = 0.0,
    this.rewardLevel = RewardLevel.standard,
    required this.updatedDate,
  });

  LoyaltyPointsModel copyWith({
    String? customerId,
    double? currentPoints,
    double? lifetimePoints,
    RewardLevel? rewardLevel,
    DateTime? updatedDate,
  }) {
    return LoyaltyPointsModel(
      customerId: customerId ?? this.customerId,
      currentPoints: currentPoints ?? this.currentPoints,
      lifetimePoints: lifetimePoints ?? this.lifetimePoints,
      rewardLevel: rewardLevel ?? this.rewardLevel,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'customerId': customerId,
      'currentPoints': currentPoints,
      'lifetimePoints': lifetimePoints,
      'rewardLevel': rewardLevel.name,
      'updatedDate': updatedDate.toIso8601String(),
    };
  }

  factory LoyaltyPointsModel.fromJson(Map<String, dynamic> json) {
    return LoyaltyPointsModel(
      customerId: json['customerId'] as String? ?? '',
      currentPoints: (json['currentPoints'] as num?)?.toDouble() ?? 0.0,
      lifetimePoints: (json['lifetimePoints'] as num?)?.toDouble() ?? 0.0,
      rewardLevel: RewardLevel.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['rewardLevel'] as String?)?.toLowerCase(),
        orElse: () => RewardLevel.standard,
      ),
      updatedDate: json['updatedDate'] != null
          ? DateTime.parse(json['updatedDate'] as String)
          : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    customerId,
    currentPoints,
    lifetimePoints,
    rewardLevel,
    updatedDate,
  ];
}