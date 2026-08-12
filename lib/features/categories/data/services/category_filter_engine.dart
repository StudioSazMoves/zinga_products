// lib/features/categories/data/services/category_filter_engine.dart

import '../../domain/models/category_model.dart';
import '../../domain/models/category_status.dart';
import '../../domain/models/category_type.dart';

class CategoryFilterConfig {
  final CategoryStatus? status;
  final CategoryType? type;
  final bool? isFeatured;
  final bool? isVisibleOnWebsite;
  final bool? isVisibleOnPos;

  const CategoryFilterConfig({
    this.status,
    this.type,
    this.isFeatured,
    this.isVisibleOnWebsite,
    this.isVisibleOnPos,
  });
}

/// Enterprise Smart Filter Engine.
class CategoryFilterEngine {
  const CategoryFilterEngine._();

  static List<CategoryModel> applyFilters(
      List<CategoryModel> categories,
      CategoryFilterConfig config,
      ) {
    return categories.where((category) {
      if (config.status != null && category.status != config.status) return false;
      if (config.type != null && category.categoryType != config.type) return false;
      if (config.isFeatured != null && category.isFeatured != config.isFeatured) return false;
      if (config.isVisibleOnWebsite != null && category.isVisibleOnWebsite != config.isVisibleOnWebsite) return false;
      if (config.isVisibleOnPos != null && category.isVisibleOnPos != config.isVisibleOnPos) return false;

      return true;
    }).toList();
  }
}