import 'package:equatable/equatable.dart';

/// Read-only Audit Log to track the lifecycle of a stock item over time.
class StockHistoryModel extends Equatable {
  final String id;
  final String stockItemId;
  final String action; // e.g., 'CREATED', 'STOCK_IN', 'TRANSFERRED', 'DAMAGED'
  final double previousQuantity;
  final double newQuantity;
  final String performedBy;
  final DateTime timestamp;
  final String? notes;

  const StockHistoryModel({
    required this.id,
    required this.stockItemId,
    required this.action,
    required this.previousQuantity,
    required this.newQuantity,
    required this.performedBy,
    required this.timestamp,
    this.notes,
  });

  StockHistoryModel copyWith({
    String? id,
    String? stockItemId,
    String? action,
    double? previousQuantity,
    double? newQuantity,
    String? performedBy,
    DateTime? timestamp,
    String? notes,
  }) {
    return StockHistoryModel(
      id: id ?? this.id,
      stockItemId: stockItemId ?? this.stockItemId,
      action: action ?? this.action,
      previousQuantity: previousQuantity ?? this.previousQuantity,
      newQuantity: newQuantity ?? this.newQuantity,
      performedBy: performedBy ?? this.performedBy,
      timestamp: timestamp ?? this.timestamp,
      notes: notes ?? this.notes,
    );
  }

  factory StockHistoryModel.fromJson(Map<String, dynamic> json) {
    return StockHistoryModel(
      id: json['id'] as String? ?? '',
      stockItemId: json['stockItemId'] as String? ?? '',
      action: json['action'] as String? ?? 'UNKNOWN',
      previousQuantity: (json['previousQuantity'] as num?)?.toDouble() ?? 0.0,
      newQuantity: (json['newQuantity'] as num?)?.toDouble() ?? 0.0,
      performedBy: json['performedBy'] as String? ?? 'SYSTEM',
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : DateTime.now(),
      notes: json['notes'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stockItemId': stockItemId,
      'action': action,
      'previousQuantity': previousQuantity,
      'newQuantity': newQuantity,
      'performedBy': performedBy,
      'timestamp': timestamp.toIso8601String(),
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [
    id, stockItemId, action, previousQuantity,
    newQuantity, performedBy, timestamp, notes
  ];
}