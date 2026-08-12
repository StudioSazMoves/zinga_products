// lib/features/production/domain/models/batch_history_model.dart

import 'package:equatable/equatable.dart';

/// Logs lifecycle audit trails and historical events for production batches.
class BatchHistoryModel extends Equatable {
  final String historyId;
  final String batchNumber;
  final String action; // e.g., Created, Status Changed, Quality Inspected, Recalled
  final String performedBy;
  final String notes;
  final DateTime timestamp;

  const BatchHistoryModel({
    required this.historyId,
    required this.batchNumber,
    required this.action,
    required this.performedBy,
    this.notes = '',
    required this.timestamp,
  });

  BatchHistoryModel copyWith({
    String? historyId,
    String? batchNumber,
    String? action,
    String? performedBy,
    String? notes,
    DateTime? timestamp,
  }) {
    return BatchHistoryModel(
      historyId: historyId ?? this.historyId,
      batchNumber: batchNumber ?? this.batchNumber,
      action: action ?? this.action,
      performedBy: performedBy ?? this.performedBy,
      notes: notes ?? this.notes,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'historyId': historyId,
      'batchNumber': batchNumber,
      'action': action,
      'performedBy': performedBy,
      'notes': notes,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory BatchHistoryModel.fromJson(Map<String, dynamic> json) {
    return BatchHistoryModel(
      historyId: json['historyId'] as String? ?? '',
      batchNumber: json['batchNumber'] as String? ?? '',
      action: json['action'] as String? ?? '',
      performedBy: json['performedBy'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      timestamp: json['timestamp'] != null ? DateTime.parse(json['timestamp'] as String) : DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [
    historyId,
    batchNumber,
    action,
    performedBy,
    notes,
    timestamp,
  ];
}