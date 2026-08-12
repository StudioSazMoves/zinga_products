// lib/features/products/domain/models/measurements/measurement_model.dart

import 'package:equatable/equatable.dart';
import 'weight_model.dart';
import 'package_type_model.dart';

/// Represents complete logistics dimensions and weights for a specific variant.
/// Crucial for Export, Freight, and Warehouse space calculations.
class MeasurementModel extends Equatable {
  final WeightModel netWeight; // Pure product weight (e.g., 500g)
  final WeightModel grossWeight; // Weight including packaging (e.g., 520g)
  final PackageTypeModel packageType;

  // Dimensions for shipping/export cartons
  final double? length;
  final double? width;
  final double? height;
  final String dimensionUnit; // e.g., 'cm', 'mm'

  const MeasurementModel({
    required this.netWeight,
    required this.grossWeight,
    required this.packageType,
    this.length,
    this.width,
    this.height,
    this.dimensionUnit = 'cm',
  });

  MeasurementModel copyWith({
    WeightModel? netWeight,
    WeightModel? grossWeight,
    PackageTypeModel? packageType,
    double? length,
    double? width,
    double? height,
    String? dimensionUnit,
  }) {
    return MeasurementModel(
      netWeight: netWeight ?? this.netWeight,
      grossWeight: grossWeight ?? this.grossWeight,
      packageType: packageType ?? this.packageType,
      length: length ?? this.length,
      width: width ?? this.width,
      height: height ?? this.height,
      dimensionUnit: dimensionUnit ?? this.dimensionUnit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'netWeight': netWeight.toJson(),
      'grossWeight': grossWeight.toJson(),
      'packageType': packageType.toJson(),
      'length': length,
      'width': width,
      'height': height,
      'dimensionUnit': dimensionUnit,
    };
  }

  factory MeasurementModel.fromJson(Map<String, dynamic> json) {
    return MeasurementModel(
      netWeight: WeightModel.fromJson(json['netWeight'] as Map<String, dynamic>),
      grossWeight: WeightModel.fromJson(json['grossWeight'] as Map<String, dynamic>),
      packageType: PackageTypeModel.fromJson(json['packageType'] as Map<String, dynamic>),
      length: (json['length'] as num?)?.toDouble(),
      width: (json['width'] as num?)?.toDouble(),
      height: (json['height'] as num?)?.toDouble(),
      dimensionUnit: json['dimensionUnit'] as String? ?? 'cm',
    );
  }

  @override
  List<Object?> get props => [
    netWeight,
    grossWeight,
    packageType,
    length,
    width,
    height,
    dimensionUnit,
  ];
}