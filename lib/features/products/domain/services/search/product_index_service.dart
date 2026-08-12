// lib/features/products/domain/services/search/product_index_service.dart

import '../../models/product_model.dart';

/// Blazing fast In-Memory Search Index using Tokenization.
/// Perfect for instant suggestions and type-ahead features.
class ProductIndexService {
  // Maps a searchable token (e.g., "herbal") to a Set of Product IDs
  final Map<String, Set<String>> _invertedIndex = {};
  final Map<String, ProductModel> _referenceMap = {};

  /// Builds the index from a master list of products.
  void buildIndex(List<ProductModel> products) {
    _invertedIndex.clear();
    _referenceMap.clear();

    for (final product in products) {
      _referenceMap[product.productId] = product;
      final tokens = _tokenizeProduct(product);

      for (final token in tokens) {
        if (!_invertedIndex.containsKey(token)) {
          _invertedIndex[token] = {};
        }
        _invertedIndex[token]!.add(product.productId);
      }
    }
  }

  /// Searches the index using partial or full tokens.
  List<ProductModel> searchTokens(String query) {
    if (query.trim().isEmpty) return [];

    final searchTokens = _tokenizeString(query);
    if (searchTokens.isEmpty) return [];

    Set<String> matchedIds = {};
    bool isFirstToken = true;

    for (final token in searchTokens) {
      Set<String> currentTokenMatches = {};

      // Partial match logic (e.g., "zin" matches "zinga")
      _invertedIndex.forEach((key, productIds) {
        if (key.startsWith(token) || key.contains(token)) {
          currentTokenMatches.addAll(productIds);
        }
      });

      if (isFirstToken) {
        matchedIds = currentTokenMatches;
        isFirstToken = false;
      } else {
        // Intersection for multiple words (e.g., "Herbal Tea")
        matchedIds = matchedIds.intersection(currentTokenMatches);
      }
    }

    return matchedIds.map((id) => _referenceMap[id]!).toList();
  }

  /// Breaks a product into searchable lowercase tokens.
  Set<String> _tokenizeProduct(ProductModel product) {
    final tokens = <String>{};
    tokens.addAll(_tokenizeString(product.productNameEnglish));
    tokens.addAll(_tokenizeString(product.sku));
    tokens.addAll(_tokenizeString(product.brand));
    if (product.scientificName != null) {
      tokens.addAll(_tokenizeString(product.scientificName!));
    }
    return tokens;
  }

  /// Splits a string into normalized, lowercase tokens.
  Set<String> _tokenizeString(String text) {
    final normalized = text.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), ' ');
    return normalized.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toSet();
  }
}