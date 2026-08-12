// lib/features/quality/domain/models/quality_parameter_model.dart

import 'package:equatable/equatable.dart';

/// Represents a specific inspection parameter (e.g., pH, Moisture, Active Compound %).
class QualityParameterModel extends Equatable {
  final String parameterId;
  final String parameterName;
  final double minValue;
  final double maxValue;
  final double measuredValue;
  final String unit;
  final bool isPassed;

  const QualityParameterModel({
    required this.parameterId,
    required this.parameterName,
    required this.minValue,
    required this.maxValue,
    required this.measuredValue,
    this.unit = '',
    required this.isPassed,
  });

  QualityParameterModel copyWith({
    String? parameterId,
    String? parameterName,
    double? minValue,
    double? maxValue,
    double? measuredValue,
    String? unit,
    bool? isPassed,
  }) {
    return QualityParameterModel(
      parameterId: parameterId ?? this.parameterId,
      parameterName: parameterName ?? this.parameterName,
      minValue: minValue ?? this.minValue,
      maxValue: maxValue ?? this.maxValue,
      measuredValue: measuredValue ?? this.measuredValue,
      unit: unit ?? this.unit,
      isPassed: isPassed ?? this.isPassed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'parameterId': parameterId,
      'parameterName': parameterName,
      'minValue': minValue,
      'maxValue': maxValue,
      'measuredValue': measuredValue,
      'unit': unit,
      'isPassed': isPassed,
    };
  }

  factory QualityParameterModel.fromJson(Map<String, dynamic> json) {
    return QualityParameterModel(
      parameterId: json['parameterId'] as String? ?? '',
      parameterName: json['parameterName'] as String? ?? '',
      minValue: (json['minValue'] as num?)?.toDouble() ?? 0.0,
      maxValue: (json['maxValue'] as num?)?.toDouble() ?? 0.0,
      measuredValue: (json['measuredValue'] as num?)?.toDouble() ?? 0.0,
      unit: json['unit'] as String? ?? '',
      isPassed: json['isPassed'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
    parameterId,
    parameterName,
    minValue,
    maxValue,
    measuredValue,
    unit,
    isPassed,
  ];
}