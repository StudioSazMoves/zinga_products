// category_status.dart

/// Enterprise lifecycle status options for categories in ZINGA PRODUCTS ERP.
enum CategoryStatus {
  active,
  inactive,
  archived,
  draft,
  hidden,
  deleted;

  String get displayName {
    switch (this) {
      case CategoryStatus.active:
        return 'Active';
      case CategoryStatus.inactive:
        return 'Inactive';
      case CategoryStatus.archived:
        return 'Archived';
      case CategoryStatus.draft:
        return 'Draft';
      case CategoryStatus.hidden:
        return 'Hidden';
      case CategoryStatus.deleted:
        return 'Deleted';
    }
  }
}