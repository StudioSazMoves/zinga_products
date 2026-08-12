// lib/features/bom/domain/models/bom_status.dart

/// Represents the lifecycle status of a Bill of Materials (BOM).
enum BomStatus {
  draft,
  active,
  underRevision,
  obsolete,
  archived;

  String toJson() => name;

  static BomStatus fromJson(String json) {
    return BomStatus.values.firstWhere(
          (e) => e.name.toLowerCase() == json.toLowerCase(),
      orElse: () => BomStatus.draft,
    );
  }
}