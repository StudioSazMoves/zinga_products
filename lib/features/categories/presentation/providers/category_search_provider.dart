// category_search_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Enterprise Notifier for handling Category search queries.
class CategorySearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void updateQuery(String query) {
    state = query;
  }

  void clearSearch() {
    state = '';
  }
}

final categorySearchProvider = NotifierProvider<CategorySearchNotifier, String>(CategorySearchNotifier.new);