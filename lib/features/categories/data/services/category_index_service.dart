// lib/features/categories/data/services/category_index_service.dart

import '../../domain/models/category_model.dart';

/// Enterprise Indexing Service for O(1) and O(log n) Instant Search performance.
class CategoryIndexService {
  final Map<String, Set<String>> _invertedIndex = {};
  final Map<String, CategoryModel> _categoryStore = {};

  void buildIndex(List<CategoryModel> categories) {
    _invertedIndex.clear();
    _categoryStore.clear();

    for (final category in categories) {
      _categoryStore[category.categoryId] = category;
      _indexCategory(category);
    }
  }

  void _indexCategory(CategoryModel category) {
    final List<String> textBlocks = [
      category.categoryCode,
      category.categoryNameEnglish,
      category.categoryNameSinhala,
      category.categoryNameTamil,
      category.description ?? '',
      category.seoTitle ?? '',
      category.seoDescription ?? '',
    ];

    for (final block in textBlocks) {
      if (block.isEmpty) continue;

      final tokens = block.toLowerCase().split(RegExp(r'\s+'));
      for (final token in tokens) {
        final cleanToken = token.replaceAll(RegExp(r'[^a-z0-9]'), '');
        if (cleanToken.isNotEmpty) {
          _invertedIndex.putIfAbsent(cleanToken, () => {}).add(category.categoryId);

          for (int i = 1; i <= cleanToken.length; i++) {
            final prefix = cleanToken.substring(0, i);
            _invertedIndex.putIfAbsent(prefix, () => {}).add(category.categoryId);
          }
        }
      }
    }
  }

  Set<String> searchIds(String query) {
    if (query.trim().isEmpty) return _categoryStore.keys.toSet();

    final tokens = query.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), '').split(RegExp(r'\s+'));
    if (tokens.isEmpty) return {};

    Set<String>? resultIds;
    for (final token in tokens) {
      if (token.isEmpty) continue;
      final matchedIds = _invertedIndex[token] ?? {};
      if (resultIds == null) {
        resultIds = Set.from(matchedIds);
      } else {
        resultIds = resultIds.intersection(matchedIds);
      }
    }
    return resultIds ?? {};
  }

  CategoryModel? getCategoryById(String id) => _categoryStore[id];
  List<CategoryModel> getAllCategories() => _categoryStore.values.toList();
}