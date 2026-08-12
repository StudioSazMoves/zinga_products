// category_type.dart

/// Enterprise structural and functional classifications for categories.
enum CategoryType {
  rootCategory,
  mainCategory,
  subCategory,
  leafCategory,
  hiddenCategory,
  virtualCategory,
  manufacturingCategory,
  salesCategory;

  String get displayName {
    switch (this) {
      case CategoryType.rootCategory:
        return 'Root Category';
      case CategoryType.mainCategory:
        return 'Main Category';
      case CategoryType.subCategory:
        return 'Sub Category';
      case CategoryType.leafCategory:
        return 'Leaf Category';
      case CategoryType.hiddenCategory:
        return 'Hidden Category';
      case CategoryType.virtualCategory:
        return 'Virtual Category';
      case CategoryType.manufacturingCategory:
        return 'Manufacturing Category';
      case CategoryType.salesCategory:
        return 'Sales Category';
    }
  }
}