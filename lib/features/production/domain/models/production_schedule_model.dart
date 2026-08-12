// lib/features/production/domain/models/production_schedule_model.dart

import 'package:equatable/equatable.dart';

/// Encapsulates enterprise timeline and shift details for a production schedule.
class ProductionScheduleModel extends Equatable {
  final String scheduleId;
  final String shiftName; // e.g., Morning Shift, Night Shift
  final DateTime plannedStartDate;
  final DateTime plannedEndDate;
  final DateTime? actualStartDate;
  final DateTime? actualEndDate;
  final String supervisorName;

  const ProductionScheduleModel({
    required this.scheduleId,
    required this.shiftName,
    required this.plannedStartDate,
    required this.plannedEndDate,
    this.actualStartDate,
    this.actualEndDate,
    required this.supervisorName,
  });

  ProductionScheduleModel copyWith({
    String? scheduleId,
    String? shiftName,
    DateTime? plannedStartDate,
    DateTime? plannedEndDate,
    DateTime? actualStartDate,
    DateTime? actualEndDate,
    String? supervisorName,
  }) {
    return ProductionScheduleModel(
      scheduleId: scheduleId ?? this.scheduleId,
      shiftName: shiftName ?? this.shiftName,
      plannedStartDate: plannedStartDate ?? this.plannedStartDate,
      plannedEndDate: plannedEndDate ?? this.plannedEndDate,
      actualStartDate: actualStartDate ?? this.actualStartDate,
      actualEndDate: actualEndDate ?? this.actualEndDate,
      supervisorName: supervisorName ?? this.supervisorName,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'scheduleId': scheduleId,
      'shiftName': shiftName,
      'plannedStartDate': plannedStartDate.toIso8601String(),
      'plannedEndDate': plannedEndDate.toIso8601String(),
      'actualStartDate': actualStartDate?.toIso8601String(),
      'actualEndDate': actualEndDate?.toIso8601String(),
      'supervisorName': supervisorName,
    };
  }

  factory ProductionScheduleModel.fromJson(Map<String, dynamic> json) {
    return ProductionScheduleModel(
      scheduleId: json['scheduleId'] as String? ?? '',
      shiftName: json['shiftName'] as String? ?? '',
      plannedStartDate: json['plannedStartDate'] != null ? DateTime.parse(json['plannedStartDate'] as String) : DateTime.now(),
      plannedEndDate: json['plannedEndDate'] != null ? DateTime.parse(json['plannedEndDate'] as String) : DateTime.now().add(const Duration(hours: 8)),
      actualStartDate: json['actualStartDate'] != null ? DateTime.parse(json['actualStartDate'] as String) : null,
      actualEndDate: json['actualEndDate'] != null ? DateTime.parse(json['actualEndDate'] as String) : null,
      supervisorName: json['supervisorName'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    scheduleId,
    shiftName,
    plannedStartDate,
    plannedEndDate,
    actualStartDate,
    actualEndDate,
    supervisorName,
  ];
}