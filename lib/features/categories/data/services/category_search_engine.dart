// lib/features/categories/data/services/category_search_engine.dart

import '../../domain/models/category_model.dart';
import 'category_index_service.dart';

/// Enterprise Search Engine supporting instant search and AI readiness.
class CategorySearchEngine {
  final CategoryIndexService _indexService;

  const CategorySearchEngine(this._indexService);

  List<CategoryModel> search(String query, {int limit = 20}) {
    if (query.trim().isEmpty) {
      return _indexService.getAllCategories().take(limit).toList();
    }

    final matchedIds = _indexService.searchIds(query);
    final results = matchedIds
        .map((id) => _indexService.getCategoryById(id))
        .whereType<CategoryModel>()
        .toList();

    final cleanQuery = query.toLowerCase().trim();
    results.sort((a, b) {
      final aName = a.categoryNameEnglish.toLowerCase();
      final bName = b.categoryNameEnglish.toLowerCase();

      final aExactMatch = aName == cleanQuery || a.categoryCode.toLowerCase() == cleanQuery ? 1 : 0;
      final bExactMatch = bName == cleanQuery || b.categoryCode.toLowerCase() == cleanQuery ? 1 : 0;

      if (aExactMatch != bExactMatch) return bExactMatch.compareTo(aExactMatch);

      // Fallback to latest created Date
      return b.createdDate.compareTo(a.createdDate);
    });

    return results.take(limit).toList();
  }

  List<String> getSuggestions(String query, {int limit = 5}) {
    if (query.trim().length < 2) return [];

    final results = search(query, limit: limit);
    return results.map((c) => c.categoryNameEnglish).toSet().toList();
  }

  Future<List<CategoryModel>> searchByAIVector(List<double> vectorEmbedding) async {
    throw UnimplementedError('AI Vector Search is ready for future implementation.');
  }
}