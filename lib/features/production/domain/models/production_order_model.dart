// lib/features/production/domain/models/production_order_model.dart

import 'package:equatable/equatable.dart';
import 'production_status.dart';
import 'production_schedule_model.dart';

/// Master Enterprise Production Order Model for ZINGA PRODUCTS Herbal Manufacturing.
class ProductionOrderModel extends Equatable {
  final String orderId;
  final String orderNumber;
  final String recipeId;
  final String recipeName;
  final String productId;
  final String productName;
  final double targetQuantity;
  final double producedQuantity;
  final String unit;
  final ProductionStatus status;
  final ProductionScheduleModel schedule;
  final String batchNumber; // Assigned finished goods batch number
  final String notes;
  final String createdBy;
  final String? approvedBy;
  final DateTime createdDate;
  final DateTime? updatedDate;

  const ProductionOrderModel({
    required this.orderId,
    required this.orderNumber,
    required this.recipeId,
    required this.recipeName,
    required this.productId,
    required this.productName,
    required this.targetQuantity,
    this.producedQuantity = 0.0,
    this.unit = 'units',
    this.status = ProductionStatus.planned,
    required this.schedule,
    required this.batchNumber,
    this.notes = '',
    required this.createdBy,
    this.approvedBy,
    required this.createdDate,
    this.updatedDate,
  });

  ProductionOrderModel copyWith({
    String? orderId,
    String? orderNumber,
    String? recipeId,
    String? recipeName,
    String? productId,
    String? productName,
    double? targetQuantity,
    double? producedQuantity,
    String? unit,
    ProductionStatus? status,
    ProductionScheduleModel? schedule,
    String? batchNumber,
    String? notes,
    String? createdBy,
    String? approvedBy,
    DateTime? createdDate,
    DateTime? updatedDate,
  }) {
    return ProductionOrderModel(
      orderId: orderId ?? this.orderId,
      orderNumber: orderNumber ?? this.orderNumber,
      recipeId: recipeId ?? this.recipeId,
      recipeName: recipeName ?? this.recipeName,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      targetQuantity: targetQuantity ?? this.targetQuantity,
      producedQuantity: producedQuantity ?? this.producedQuantity,
      unit: unit ?? this.unit,
      status: status ?? this.status,
      schedule: schedule ?? this.schedule,
      batchNumber: batchNumber ?? this.batchNumber,
      notes: notes ?? this.notes,
      createdBy: createdBy ?? this.createdBy,
      approvedBy: approvedBy ?? this.approvedBy,
      createdDate: createdDate ?? this.createdDate,
      updatedDate: updatedDate ?? this.updatedDate,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'orderId': orderId,
      'orderNumber': orderNumber,
      'recipeId': recipeId,
      'recipeName': recipeName,
      'productId': productId,
      'productName': productName,
      'targetQuantity': targetQuantity,
      'producedQuantity': producedQuantity,
      'unit': unit,
      'status': status.toJson(),
      'schedule': schedule.toJson(),
      'batchNumber': batchNumber,
      'notes': notes,
      'createdBy': createdBy,
      'approvedBy': approvedBy,
      'createdDate': createdDate.toIso8601String(),
      'updatedDate': updatedDate?.toIso8601String(),
    };
  }

  factory ProductionOrderModel.fromJson(Map<String, dynamic> json) {
    return ProductionOrderModel(
      orderId: json['orderId'] as String? ?? '',
      orderNumber: json['orderNumber'] as String? ?? '',
      recipeId: json['recipeId'] as String? ?? '',
      recipeName: json['recipeName'] as String? ?? '',
      productId: json['productId'] as String? ?? '',
      productName: json['productName'] as String? ?? '',
      targetQuantity: (json['targetQuantity'] as num?)?.toDouble() ?? 0.0,
      producedQuantity: (json['producedQuantity'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? 'units',
      status: json['status'] != null ? ProductionStatus.fromJson(json['status'] as String) : ProductionStatus.planned,
      schedule: json['schedule'] != null
          ? ProductionScheduleModel.fromJson(json['schedule'] as Map<String, dynamic>)
          : ProductionScheduleModel(
        scheduleId: '',
        shiftName: 'Standard',
        plannedStartDate: DateTime.now(),
        plannedEndDate: DateTime.now().add(const Duration(hours: 8)),
        supervisorName: '',
      ),
      batchNumber: json['batchNumber'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      createdBy: json['createdBy'] as String? ?? '',
      approvedBy: json['approvedBy'] as String?,
      createdDate: json['createdDate'] != null ? DateTime.parse(json['createdDate'] as String) : DateTime.now(),
      updatedDate: json['updatedDate'] != null ? DateTime.parse(json['updatedDate'] as String) : null,
    );
  }

  @override
  List<Object?> get props => [
    orderId,
    orderNumber,
    recipeId,
    recipeName,
    productId,
    productName,
    targetQuantity,
    producedQuantity,
    unit,
    status,
    schedule,
    batchNumber,
    notes,
    createdBy,
    approvedBy,
    createdDate,
    updatedDate,
  ];
}