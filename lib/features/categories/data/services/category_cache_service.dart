// lib/features/categories/data/services/category_cache_service.dart

import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/category_model.dart';

/// Enterprise Caching Service with Advanced Search and Pagination Query Caching.
class CategoryCacheService {
  final SharedPreferences _prefs;
  static const String _masterCacheKey = 'zinga_categories_master_cache';
  static const String _searchQueryCachePrefix = 'zinga_search_q_';

  const CategoryCacheService(this._prefs);

  Future<void> cacheMasterList(List<CategoryModel> categories) async {
    final String jsonString = jsonEncode(categories.map((c) => c.toJson()).toList());
    await _prefs.setString(_masterCacheKey, jsonString);
  }

  List<CategoryModel> getMasterList() {
    final String? jsonString = _prefs.getString(_masterCacheKey);
    if (jsonString == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> cacheSearchResult(String query, List<CategoryModel> results) async {
    if (query.trim().isEmpty) return;
    final String safeQuery = query.toLowerCase().trim();
    final String key = '$_searchQueryCachePrefix$safeQuery';

    final String jsonString = jsonEncode(results.map((c) => c.toJson()).toList());
    await _prefs.setString(key, jsonString);
  }

  List<CategoryModel>? getCachedSearchResult(String query) {
    if (query.trim().isEmpty) return null;
    final String safeQuery = query.toLowerCase().trim();
    final String key = '$_searchQueryCachePrefix$safeQuery';

    final String? jsonString = _prefs.getString(key);
    if (jsonString == null) return null;

    try {
      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      return decoded.map((e) => CategoryModel.fromJson(e as Map<String, dynamic>)).toList();
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSearchCache() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(_searchQueryCachePrefix)).toList();
    for (final key in keys) {
      await _prefs.remove(key);
    }
  }

  Future<void> clearAllCache() async {
    await clearSearchCache();
    await _prefs.remove(_masterCacheKey);
  }
}