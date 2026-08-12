// lib/features/search/presentation/controllers/spotlight_controller.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';

// 🔴 1. StateProvider වෙනුවට අලුත් NotifierProvider ක්‍රමය
class SearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  // සර්ච් කරන වචනය අප්ඩේට් කරන්න
  void updateQuery(String query) {
    state = query;
  }

  // සර්ච් එක හිස් කරන්න
  void clear() {
    state = '';
  }
}

final searchQueryProvider = NotifierProvider<SearchQueryNotifier, String>(() {
  return SearchQueryNotifier();
});

// 2. Dummy Data - Search Results Provider
final searchResultsProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final query = ref.watch(searchQueryProvider).toLowerCase();
  if (query.isEmpty) return [];

  final allData = [
    {'title': 'Paracetamol 500mg', 'type': 'Product', 'icon': '💊', 'id': 'PRD-001'},
    {'title': 'Kamal Perera', 'type': 'Customer', 'icon': '👤', 'id': 'CUS-045'},
    {'title': 'INV-2026-085', 'type': 'Invoice', 'icon': '🧾', 'id': 'INV-085'},
    {'title': 'Warehouse Colombo', 'type': 'Location', 'icon': '🏢', 'id': 'WH-01'},
  ];

  return allData.where((item) =>
  item['title'].toString().toLowerCase().contains(query) ||
      item['type'].toString().toLowerCase().contains(query)
  ).toList();
});