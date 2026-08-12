// lib/features/transfer/domain/models/warehouse_transfer_timeline_model.dart

class WarehouseTransferTimelineModel {
  final String id;
  final String transferNumber;
  final String status;
  final String userId;
  final String remarks;
  final String timestamp;

  const WarehouseTransferTimelineModel({
    required this.id,
    required this.transferNumber,
    required this.status,
    required this.userId,
    required this.remarks,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transferNumber': transferNumber,
      'status': status,
      'userId': userId,
      'remarks': remarks,
      'timestamp': timestamp,
    };
  }

  factory WarehouseTransferTimelineModel.fromJson(Map<String, dynamic> json) {
    return WarehouseTransferTimelineModel(
      id: json['id']?.toString() ?? '',
      transferNumber: json['transferNumber']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      userId: json['userId']?.toString() ?? '',
      remarks: json['remarks']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
    );
  }
}