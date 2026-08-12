import 'package:equatable/equatable.dart';

enum StockAdjustmentType { addition, subtraction, damage, returnItem }
enum StockAdjustmentStatus { pending, approved, rejected }

/// Handles manual stock corrections, damages, and returns.
class StockAdjustmentModel extends Equatable {
  final String id;
  final String stockItemId;
  final String warehouseId;
  final StockAdjustmentType type;
  final StockAdjustmentStatus status;
  final double quantity;
  final String reason;
  final String requestedBy;
  final String? approvedBy;
  final DateTime timestamp;

  const StockAdjustmentModel({
    required this.id,
    required this.stockItemId,
    required this.warehouseId,
    required this.type,
    this.status = StockAdjustmentStatus.pending,
    required this.quantity,
    required this.reason,
    required this.requestedBy,
    this.approvedBy,
    required this.timestamp,
  });

  StockAdjustmentModel copyWith({
    String? id,
    String? stockItemId,
    String? warehouseId,
    StockAdjustmentType? type,
    StockAdjustmentStatus? status,
    double? quantity,
    String? reason,
    String? requestedBy,
    String? approvedBy,
    DateTime? timestamp,
  }) {
    return StockAdjustmentModel(
      id: id ?? this.id,
      stockItemId: stockItemId ?? this.stockItemId,
      warehouseId: warehouseId ?? this.warehouseId,
      type: type ?? this.type,
      status: status ?? this.status,
      quantity: quantity ?? this.quantity,
      reason: reason ?? this.reason,
      requestedBy: requestedBy ?? this.requestedBy,
      approvedBy: approvedBy ?? this.approvedBy,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  factory StockAdjustmentModel.fromJson(Map<String, dynamic> json) {
    return StockAdjustmentModel(
      id: json['id'] as String? ?? '',
      stockItemId: json['stockItemId'] as String? ?? '',
      warehouseId: json['warehouseId'] as String? ?? '',
      type: StockAdjustmentType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => StockAdjustmentType.addition,
      ),
      status: StockAdjustmentStatus.values.firstWhere(
            (e) => e.name == json['status'],
        orElse: () => StockAdjustmentStatus.pending,
      ),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      reason: json['reason'] as String? ?? '',
      requestedBy: json['requestedBy'] as String? ?? '',
      approvedBy: json['approvedBy'] as String?,
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stockItemId': stockItemId,
      'warehouseId': warehouseId,
      'type': type.name,
      'status': status.name,
      'quantity': quantity,
      'reason': reason,
      'requestedBy': requestedBy,
      'approvedBy': approvedBy,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id, stockItemId, warehouseId, type, status,
    quantity, reason, requestedBy, approvedBy, timestamp
  ];
}