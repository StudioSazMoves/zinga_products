// lib/features/categories/data/services/category_sort_engine.dart

import '../../domain/models/category_model.dart';

enum CategorySortField { name, code, createdDate, updatedDate }
enum SortDirection { ascending, descending }

/// Enterprise Sorting Engine ensuring stable and fast sorting algorithms.
class CategorySortEngine {
  const CategorySortEngine._();

  static List<CategoryModel> sort(
      List<CategoryModel> categories, {
        required CategorySortField field,
        SortDirection direction = SortDirection.ascending,
      }) {
    final sortedList = List<CategoryModel>.from(categories);

    sortedList.sort((a, b) {
      int comparison = 0;

      switch (field) {
        case CategorySortField.name:
          comparison = a.categoryNameEnglish.toLowerCase().compareTo(b.categoryNameEnglish.toLowerCase());
          break;
        case CategorySortField.code:
          comparison = a.categoryCode.toLowerCase().compareTo(b.categoryCode.toLowerCase());
          break;
        case CategorySortField.createdDate:
          comparison = a.createdDate.compareTo(b.createdDate);
          break;
        case CategorySortField.updatedDate:
          comparison = a.updatedDate.compareTo(b.updatedDate);
          break;
      }

      return direction == SortDirection.ascending ? comparison : -comparison;
    });

    return sortedList;
  }
}