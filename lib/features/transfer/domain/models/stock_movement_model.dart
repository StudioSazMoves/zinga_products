// lib/features/transfer/domain/models/stock_movement_model.dart

class StockMovementModel {
  final String id;
  final String transferNumber;
  final String productId;
  final String batchNumber;
  final String expiryDate;
  final double quantity;
  final String sourceWarehouse;
  final String destinationWarehouse;
  final String movementType;
  final String status;
  final String userId;
  final String timestamp;

  const StockMovementModel({
    required this.id,
    required this.transferNumber,
    required this.productId,
    required this.batchNumber,
    required this.expiryDate,
    required this.quantity,
    required this.sourceWarehouse,
    required this.destinationWarehouse,
    required this.movementType,
    required this.status,
    required this.userId,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transferNumber': transferNumber,
      'productId': productId,
      'batchNumber': batchNumber,
      'expiryDate': expiryDate,
      'quantity': quantity,
      'sourceWarehouse': sourceWarehouse,
      'destinationWarehouse': destinationWarehouse,
      'movementType': movementType,
      'status': status,
      'userId': userId,
      'timestamp': timestamp,
    };
  }

  factory StockMovementModel.fromJson(Map<String, dynamic> json) {
    return StockMovementModel(
      id: json['id']?.toString() ?? '',
      transferNumber: json['transferNumber']?.toString() ?? '',
      productId: json['productId']?.toString() ?? '',
      batchNumber: json['batchNumber']?.toString() ?? '',
      expiryDate: json['expiryDate']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      sourceWarehouse: json['sourceWarehouse']?.toString() ?? '',
      destinationWarehouse: json['destinationWarehouse']?.toString() ?? '',
      movementType: json['movementType']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }
}