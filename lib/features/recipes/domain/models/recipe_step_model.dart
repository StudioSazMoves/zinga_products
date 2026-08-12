// lib/features/recipes/domain/models/recipe_step_model.dart

import 'package:equatable/equatable.dart';

/// Supported manufacturing process categories for herbal products.
enum RecipeStepType { mixing, heating, drying, grinding, packing, qualityInspection, other }

/// Represents an individual operational step in a manufacturing recipe.
class RecipeStepModel extends Equatable {
  final int stepNumber;
  final String stepTitle;
  final RecipeStepType stepType;
  final String instructions;
  final double durationInMinutes;
  final double? targetTemperatureCelsius;
  final String equipmentRequired;
  final String qualityParameterCheck;

  const RecipeStepModel({
    required this.stepNumber,
    required this.stepTitle,
    required this.stepType,
    required this.instructions,
    this.durationInMinutes = 0.0,
    this.targetTemperatureCelsius,
    this.equipmentRequired = '',
    this.qualityParameterCheck = '',
  });

  RecipeStepModel copyWith({
    int? stepNumber,
    String? stepTitle,
    RecipeStepType? stepType,
    String? instructions,
    double? durationInMinutes,
    double? targetTemperatureCelsius,
    String? equipmentRequired,
    String? qualityParameterCheck,
  }) {
    return RecipeStepModel(
      stepNumber: stepNumber ?? this.stepNumber,
      stepTitle: stepTitle ?? this.stepTitle,
      stepType: stepType ?? this.stepType,
      instructions: instructions ?? this.instructions,
      durationInMinutes: durationInMinutes ?? this.durationInMinutes,
      targetTemperatureCelsius: targetTemperatureCelsius ?? this.targetTemperatureCelsius,
      equipmentRequired: equipmentRequired ?? this.equipmentRequired,
      qualityParameterCheck: qualityParameterCheck ?? this.qualityParameterCheck,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stepNumber': stepNumber,
      'stepTitle': stepTitle,
      'stepType': stepType.name,
      'instructions': instructions,
      'durationInMinutes': durationInMinutes,
      'targetTemperatureCelsius': targetTemperatureCelsius,
      'equipmentRequired': equipmentRequired,
      'qualityParameterCheck': qualityParameterCheck,
    };
  }

  factory RecipeStepModel.fromJson(Map<String, dynamic> json) {
    return RecipeStepModel(
      stepNumber: json['stepNumber'] as int? ?? 1,
      stepTitle: json['stepTitle'] as String? ?? '',
      stepType: RecipeStepType.values.firstWhere(
            (e) => e.name.toLowerCase() == (json['stepType'] as String?)?.toLowerCase(),
        orElse: () => RecipeStepType.mixing,
      ),
      instructions: json['instructions'] as String? ?? '',
      durationInMinutes: (json['durationInMinutes'] as num?)?.toDouble() ?? 0.0,
      targetTemperatureCelsius: (json['targetTemperatureCelsius'] as num?)?.toDouble(),
      equipmentRequired: json['equipmentRequired'] as String? ?? '',
      qualityParameterCheck: json['qualityParameterCheck'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [
    stepNumber,
    stepTitle,
    stepType,
    instructions,
    durationInMinutes,
    targetTemperatureCelsius,
    equipmentRequired,
    qualityParameterCheck,
  ];
}