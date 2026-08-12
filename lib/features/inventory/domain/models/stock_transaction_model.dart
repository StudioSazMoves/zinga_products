import 'package:equatable/equatable.dart';

enum StockTransactionType { stockIn, stockOut }

/// Records standard movements of stock (Inwards from suppliers, Outwards to customers/orders).
class StockTransactionModel extends Equatable {
  final String id;
  final String stockItemId;
  final String productId;
  final String warehouseId;
  final StockTransactionType type;
  final double quantity;
  final String? referenceId; // e.g., Order ID, PO Number
  final DateTime timestamp;
  final String performedBy;
  final String? remarks;

  const StockTransactionModel({
    required this.id,
    required this.stockItemId,
    required this.productId,
    required this.warehouseId,
    required this.type,
    required this.quantity,
    this.referenceId,
    required this.timestamp,
    required this.performedBy,
    this.remarks,
  });

  StockTransactionModel copyWith({
    String? id,
    String? stockItemId,
    String? productId,
    String? warehouseId,
    StockTransactionType? type,
    double? quantity,
    String? referenceId,
    DateTime? timestamp,
    String? performedBy,
    String? remarks,
  }) {
    return StockTransactionModel(
      id: id ?? this.id,
      stockItemId: stockItemId ?? this.stockItemId,
      productId: productId ?? this.productId,
      warehouseId: warehouseId ?? this.warehouseId,
      type: type ?? this.type,
      quantity: quantity ?? this.quantity,
      referenceId: referenceId ?? this.referenceId,
      timestamp: timestamp ?? this.timestamp,
      performedBy: performedBy ?? this.performedBy,
      remarks: remarks ?? this.remarks,
    );
  }

  factory StockTransactionModel.fromJson(Map<String, dynamic> json) {
    return StockTransactionModel(
      id: json['id'] as String? ?? '',
      stockItemId: json['stockItemId'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      warehouseId: json['warehouseId'] as String? ?? '',
      type: StockTransactionType.values.firstWhere(
            (e) => e.name == json['type'],
        orElse: () => StockTransactionType.stockIn,
      ),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      referenceId: json['referenceId'] as String?,
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : DateTime.now(),
      performedBy: json['performedBy'] as String? ?? 'SYSTEM',
      remarks: json['remarks'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stockItemId': stockItemId,
      'productId': productId,
      'warehouseId': warehouseId,
      'type': type.name,
      'quantity': quantity,
      'referenceId': referenceId,
      'timestamp': timestamp.toIso8601String(),
      'performedBy': performedBy,
      'remarks': remarks,
    };
  }

  @override
  List<Object?> get props => [
    id, stockItemId, productId, warehouseId, type,
    quantity, referenceId, timestamp, performedBy, remarks
  ];
}