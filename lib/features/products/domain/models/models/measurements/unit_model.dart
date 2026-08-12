// lib/features/products/domain/models/measurements/unit_model.dart

import 'package:equatable/equatable.dart';

/// Represents a standardized unit of measurement.
class UnitModel extends Equatable {
  final String code; // e.g., 'g', 'kg', 'ml', 'pcs'
  final String name; // e.g., 'Grams', 'Kilograms', 'Pieces'

  const UnitModel({
    required this.code,
    required this.name,
  });

  UnitModel copyWith({
    String? code,
    String? name,
  }) {
    return UnitModel(
      code: code ?? this.code,
      name: name ?? this.name,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'name': name,
    };
  }

  factory UnitModel.fromJson(Map<String, dynamic> json) {
    return UnitModel(
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [code, name];
}