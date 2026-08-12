// lib/features/products/domain/models/tracking/batch_model.dart

import 'package:equatable/equatable.dart';
import 'expiry_model.dart';

enum BatchStatus { quarantine, released, recalled, exhausted }

/// Enterprise Batch & Lot tracking model for Manufacturing and Export.
class BatchModel extends Equatable {
  final String batchId;
  final String variantId;
  final String batchNumber;
  final String lotNumber;
  final ExpiryModel expiry;

  // Inventory tracking per batch (Crucial for FIFO/FEFO)
  final int initialQuantity;
  final int currentQuantity;

  final BatchStatus status;
  final String? factoryLocation; // Traceability origin

  const BatchModel({
    required this.batchId,
    required this.variantId,
    required this.batchNumber,
    required this.lotNumber,
    required this.expiry,
    required this.initialQuantity,
    required this.currentQuantity,
    this.status = BatchStatus.quarantine, // Default to quarantine until QC passes
    this.factoryLocation,
  });

  BatchModel copyWith({
    String? batchId,
    String? variantId,
    String? batchNumber,
    String? lotNumber,
    ExpiryModel? expiry,
    int? initialQuantity,
    int? currentQuantity,
    BatchStatus? status,
    String? factoryLocation,
  }) {
    return BatchModel(
      batchId: batchId ?? this.batchId,
      variantId: variantId ?? this.variantId,
      batchNumber: batchNumber ?? this.batchNumber,
      lotNumber: lotNumber ?? this.lotNumber,
      expiry: expiry ?? this.expiry,
      initialQuantity: initialQuantity ?? this.initialQuantity,
      currentQuantity: currentQuantity ?? this.currentQuantity,
      status: status ?? this.status,
      factoryLocation: factoryLocation ?? this.factoryLocation,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'batchId': batchId,
      'variantId': variantId,
      'batchNumber': batchNumber,
      'lotNumber': lotNumber,
      'expiry': expiry.toJson(),
      'initialQuantity': initialQuantity,
      'currentQuantity': currentQuantity,
      'status': status.name,
      'factoryLocation': factoryLocation,
    };
  }

  factory BatchModel.fromJson(Map<String, dynamic> json) {
    return BatchModel(
      batchId: json['batchId'] as String? ?? '',
      variantId: json['variantId'] as String? ?? '',
      batchNumber: json['batchNumber'] as String? ?? '',
      lotNumber: json['lotNumber'] as String? ?? '',
      expiry: ExpiryModel.fromJson(json['expiry'] as Map<String, dynamic>),
      initialQuantity: json['initialQuantity'] as int? ?? 0,
      currentQuantity: json['currentQuantity'] as int? ?? 0,
      status: BatchStatus.values.firstWhere(
            (e) => e.name == json['status'],
        orElse: () => BatchStatus.quarantine,
      ),
      factoryLocation: json['factoryLocation'] as String?,
    );
  }

  @override
  List<Object?> get props => [
    batchId,
    variantId,
    batchNumber,
    lotNumber,
    expiry,
    initialQuantity,
    currentQuantity,
    status,
    factoryLocation,
  ];
}