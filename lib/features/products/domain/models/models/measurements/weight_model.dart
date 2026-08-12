// lib/features/products/domain/models/measurements/weight_model.dart

import 'package:equatable/equatable.dart';
import 'unit_model.dart';

/// Represents a specific weight value tied to a unit of measurement.
class WeightModel extends Equatable {
  final double value; // e.g., 100, 250, 1
  final UnitModel unit;

  const WeightModel({
    required this.value,
    required this.unit,
  });

  WeightModel copyWith({
    double? value,
    UnitModel? unit,
  }) {
    return WeightModel(
      value: value ?? this.value,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'unit': unit.toJson(),
    };
  }

  factory WeightModel.fromJson(Map<String, dynamic> json) {
    return WeightModel(
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] != null
          ? UnitModel.fromJson(json['unit'] as Map<String, dynamic>)
          : const UnitModel(code: 'g', name: 'Grams'),
    );
  }

  @override
  List<Object?> get props => [value, unit];
}