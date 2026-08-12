// lib/features/production/domain/models/material_waste_type.dart

/// Represents the classification of material waste during production.
enum MaterialWasteType {
  processWaste,
  spillage,
  qualityRejection,
  other;

  String toJson() => name;

  static MaterialWasteType fromJson(String json) {
    return MaterialWasteType.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => MaterialWasteType.processWaste,
    );
  }
}