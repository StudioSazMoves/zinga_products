import 'package:equatable/equatable.dart';

enum StockTransferStatus { pending, inTransit, completed, cancelled }

/// Manages the transfer of stock between different Zinga Products warehouses.
class StockTransferModel extends Equatable {
  final String id;
  final String productId;
  final String fromWarehouseId;
  final String toWarehouseId;
  final double quantity;
  final StockTransferStatus status;
  final String requestedBy;
  final String? approvedBy;
  final String? driverDetails;
  final DateTime requestedDate;
  final DateTime? shippedDate;
  final DateTime? receivedDate;

  const StockTransferModel({
    required this.id,
    required this.productId,
    required this.fromWarehouseId,
    required this.toWarehouseId,
    required this.quantity,
    this.status = StockTransferStatus.pending,
    required this.requestedBy,
    this.approvedBy,
    this.driverDetails,
    required this.requestedDate,
    this.shippedDate,
    this.receivedDate,
  });

  StockTransferModel copyWith({
    String? id,
    String? productId,
    String? fromWarehouseId,
    String? toWarehouseId,
    double? quantity,
    StockTransferStatus? status,
    String? requestedBy,
    String? approvedBy,
    String? driverDetails,
    DateTime? requestedDate,
    DateTime? shippedDate,
    DateTime? receivedDate,
  }) {
    return StockTransferModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      fromWarehouseId: fromWarehouseId ?? this.fromWarehouseId,
      toWarehouseId: toWarehouseId ?? this.toWarehouseId,
      quantity: quantity ?? this.quantity,
      status: status ?? this.status,
      requestedBy: requestedBy ?? this.requestedBy,
      approvedBy: approvedBy ?? this.approvedBy,
      driverDetails: driverDetails ?? this.driverDetails,
      requestedDate: requestedDate ?? this.requestedDate,
      shippedDate: shippedDate ?? this.shippedDate,
      receivedDate: receivedDate ?? this.receivedDate,
    );
  }

  factory StockTransferModel.fromJson(Map<String, dynamic> json) {
    return StockTransferModel(
      id: json['id'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      fromWarehouseId: json['fromWarehouseId'] as String? ?? '',
      toWarehouseId: json['toWarehouseId'] as String? ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      status: StockTransferStatus.values.firstWhere(
            (e) => e.name == json['status'],
        orElse: () => StockTransferStatus.pending,
      ),
      requestedBy: json['requestedBy'] as String? ?? '',
      approvedBy: json['approvedBy'] as String?,
      driverDetails: json['driverDetails'] as String?,
      requestedDate: json['requestedDate'] != null ? DateTime.parse(json['requestedDate'] as String) : DateTime.now(),
      shippedDate: json['shippedDate'] != null ? DateTime.parse(json['shippedDate'] as String) : null,
      receivedDate: json['receivedDate'] != null ? DateTime.parse(json['receivedDate'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'fromWarehouseId': fromWarehouseId,
      'toWarehouseId': toWarehouseId,
      'quantity': quantity,
      'status': status.name,
      'requestedBy': requestedBy,
      'approvedBy': approvedBy,
      'driverDetails': driverDetails,
      'requestedDate': requestedDate.toIso8601String(),
      'shippedDate': shippedDate?.toIso8601String(),
      'receivedDate': receivedDate?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [
    id, productId, fromWarehouseId, toWarehouseId, quantity,
    status, requestedBy, approvedBy, driverDetails,
    requestedDate, shippedDate, receivedDate
  ];
}